import { Server as SocketIOServer, Socket } from 'socket.io';
import http from 'http';
import jwt from 'jsonwebtoken';
import { prisma } from '../config/database';
import { env } from '../config/env';
import { resolveBabyAccess, isValidUuid } from '../services/accessControl';

export class WebsocketServerManager {
  private static instance?: WebsocketServerManager;
  private io?: SocketIOServer;

  private activeCameras = new Map<string, string>(); // babyId -> socketId

  private constructor() {}

  public static getInstance(): WebsocketServerManager {
    if (!WebsocketServerManager.instance) {
      WebsocketServerManager.instance = new WebsocketServerManager();
    }
    return WebsocketServerManager.instance;
  }

  /**
   * Initializes the Socket.IO server attached to the HTTP server.
   */
  public initialize(server: http.Server): void {
    this.io = new SocketIOServer(server, {
      maxHttpBufferSize: 64 * 1024, // 64KB max packet buffer to prevent buffer-exhaustion DoS
      cors: {
        origin: (requestOrigin, callback) => {
          if (!requestOrigin) return callback(null, true);
          const clean = requestOrigin.trim().replace(/\/$/, '').toLowerCase();
          const allowedOrigins = env.allowedOrigins.map((o) => o.replace(/\/$/, '').toLowerCase());
          const isLocalDevOrigin =
            !env.isProduction &&
            /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/i.test(clean);

          if (isLocalDevOrigin || allowedOrigins.includes(clean)) {
            callback(null, true);
          } else {
            callback(new Error('CORS policy: Origin not allowed.'));
          }
        },
        credentials: true,
        methods: ['GET', 'POST'],
      },
    });

    this.startPermissionExpirationWorker();

    // 1. Authenticate all socket connections using JWT middleware
    this.io.use(async (socket, next) => {
      try {
        console.log('[Socket.IO] Authenticating incoming connection...');

        let token = (socket.handshake.auth?.token || socket.handshake.query?.token) as string;

        // If not found, try to extract from Authorization header
        if (!token && socket.handshake.headers.authorization) {
          const parts = socket.handshake.headers.authorization.split(' ');
          if (parts.length === 2 && parts[0] === 'Bearer') {
            token = parts[1];
          } else {
            token = socket.handshake.headers.authorization;
          }
        }

        // Clean up "Bearer " prefixes if present
        if (token && token.startsWith('Bearer ')) {
          token = token.slice(7);
        }

        if (!token) {
          console.warn('[Socket.IO] Connection rejected: Missing token.');
          return next(new Error('Unauthorized: Missing JWT token parameter.'));
        }

        let decoded: any;
        try {
          const cleanToken = token.trim().replace(/^Bearer\s+/i, '').replace(/^"|"$/g, '');
          decoded = jwt.verify(cleanToken, env.JWT_SECRET, { algorithms: ['HS256'] }) as any;
          console.log('[Socket.IO] JWT verification result: SUCCESS');
        } catch (jwtErr: any) {
          console.warn(`[Socket.IO] JWT verification result: FAILED (${jwtErr.message})`);
          return next(new Error(`Unauthorized: ${jwtErr.message}`));
        }

        const userId = decoded.userId;
        const role = decoded.role;
        console.log('[Socket.IO] Authenticated userId:', userId);

        // Fetch authorized babies list for this user
        const babyIds = await this.fetchAuthorizedBabies(userId, role);

        // Store user metadata on the socket object
        socket.data = {
          userId,
          role,
          babyIds,
        };

        next();
      } catch (err: any) {
        console.warn(`[Socket.IO] Connection rejected: ${err.message || 'Invalid token.'}`);
        next(new Error(err.message || 'Unauthorized: Invalid token.'));
      }
    });

    // 2. Handle connection and room event subscriptions
    this.io.on('connection', (socket: Socket) => {
      const { userId, role, babyIds } = socket.data;
      console.log(`[Socket.IO] New connection: Socket ID ${socket.id}, User ID ${userId} (Role: ${role})`);

      // Automatically join personal user room for direct push notifications & access revocation events
      if (userId) {
        const userRoom = `user:${userId}`;
        socket.join(userRoom);
        console.log(`[Socket.IO] Socket ${socket.id} joined personal room ${userRoom}`);
      }

      // Per-socket event rate limiting & oversized payload protection
      const socketMessageTimestamps: number[] = [];
      const MAX_EVENTS_PER_WINDOW = 30; // Max 30 events per 3-second window
      const WINDOW_MS = 3000;
      const MAX_PAYLOAD_BYTES = 32 * 1024; // 32KB per event payload

      socket.use(([event, ...args], next) => {
        const now = Date.now();
        while (socketMessageTimestamps.length > 0 && socketMessageTimestamps[0] <= now - WINDOW_MS) {
          socketMessageTimestamps.shift();
        }

        if (socketMessageTimestamps.length >= MAX_EVENTS_PER_WINDOW) {
          console.warn(`[Socket.IO] Event rate limit exceeded for socket ${socket.id} (User: ${userId}). Dropping event '${event}'.`);
          socket.emit('rate_limit_exceeded', { message: 'Too many messages sent. Please slow down.' });
          return;
        }
        socketMessageTimestamps.push(now);

        // Reject oversized string or object payloads
        for (const arg of args) {
          if (typeof arg === 'string' && arg.length > MAX_PAYLOAD_BYTES) {
            console.warn(`[Socket.IO] Oversized string payload rejected on event '${event}' from socket ${socket.id}`);
            socket.emit('error', { message: 'Payload size exceeds limit.' });
            return;
          }
          if (arg && typeof arg === 'object') {
            try {
              if (JSON.stringify(arg).length > MAX_PAYLOAD_BYTES) {
                console.warn(`[Socket.IO] Oversized JSON payload rejected on event '${event}' from socket ${socket.id}`);
                socket.emit('error', { message: 'Payload size exceeds limit.' });
                return;
              }
            } catch {}
          }
        }

        next();
      });



      socket.on('join:baby', async (payload: any) => {
        const babyId = typeof payload === 'string' ? payload : payload?.babyId;
        if (!babyId || typeof babyId !== 'string' || !isValidUuid(babyId)) {
          console.warn(`[Socket.IO] Socket ${socket.id} (User ${userId}) rejected join:baby: Invalid babyId format (${babyId})`);
          socket.emit('join:error', { babyId, message: 'Invalid or malformed baby ID format.' });
          return;
        }

        const authorized = await resolveBabyAccess(userId, role, babyId, 'telemetry');
        if (authorized) {
          const roomName = `baby:${babyId}`;
          socket.join(roomName);
          console.log(`[Socket.IO] Socket ${socket.id} (User ${userId}) joined room ${roomName}`);
          socket.emit('joined:baby', { babyId, status: 'success' });
        } else {
          console.warn(`[Socket.IO] Socket ${socket.id} (User ${userId}) unauthorized join:baby attempt for baby ${babyId}`);
          socket.emit('join:error', { babyId, message: 'Unauthorized access to this baby feed.' });
        }
      });     
      socket.on('leave:baby', (payload: any) => {
        const babyId = typeof payload === 'string' ? payload : payload?.babyId;
        if (!babyId || typeof babyId !== 'string') return;
        const roomName = `baby:${babyId}`;
        socket.leave(roomName);
        console.log(`[Socket.IO] Socket ${socket.id} (User ${userId}) left room ${roomName}`);
        socket.emit('left:baby', { babyId });
      });

      // --- WebRTC Signaling Events ---
      socket.on('join-room', async (data: any) => {
        if (!data || typeof data !== 'object') {
          socket.emit('join:error', { message: 'Invalid payload: Expected JSON object.' });
          return;
        }

        const { babyId, role: roomRole } = data;
        if (!babyId || typeof babyId !== 'string' || !isValidUuid(babyId)) {
          socket.emit('join:error', { babyId, message: 'Invalid or malformed baby ID format.' });
          return;
        }

        if (roomRole !== 'camera' && roomRole !== 'viewer') {
          socket.emit('join:error', { babyId, message: 'Invalid room role: must be camera or viewer.' });
          return;
        }

        // Camera source role must only be allowed for parent/owner or ADMIN
        if (roomRole === 'camera') {
          const isAdmin = typeof role === 'string' && role.trim().toUpperCase() === 'ADMIN';
          let isOwner = false;
          if (!isAdmin) {
            const baby = await prisma.baby.findUnique({
              where: { id: babyId.trim() },
              select: { parentId: true, deletedAt: true },
            });
            isOwner = Boolean(baby && baby.deletedAt === null && baby.parentId === userId);
          }

          if (!isAdmin && !isOwner) {
            console.warn(`[Socket.IO] Socket ${socket.id} (User ${userId}) unauthorized camera streaming source attempt for baby ${babyId}`);
            socket.emit('join:error', { babyId, message: 'Unauthorized: Camera streaming source is restricted to baby owner or ADMIN.' });
            return;
          }
        } else {
          // viewer role requires camera capability
          const authorized = await resolveBabyAccess(userId, role, babyId, 'camera');
          if (!authorized) {
            console.warn(`[Socket.IO] Socket ${socket.id} (User ${userId}) unauthorized viewer attempt for baby ${babyId}`);
            socket.emit('join:error', { babyId, message: 'Unauthorized: Camera viewing capability required.' });
            return;
          }
        }

        const roomName = `webrtc:baby:${babyId}`;
        socket.join(roomName);
        console.log(`[Socket.IO] Socket ${socket.id} (User ${userId}) joined WebRTC room ${roomName} as ${roomRole}`);

        if (roomRole === 'camera') {
          this.activeCameras.set(babyId, socket.id);
          // Notify room that camera is online
          socket.to(roomName).emit('camera-status', { babyId, status: 'online', cameraSocketId: socket.id });
          socket.emit('camera-status', { babyId, status: 'online', cameraSocketId: socket.id });
          console.log(`[Socket.IO] Camera registered for baby ${babyId}: ${socket.id}`);

          // Notify the newly connected camera about existing viewers in the room
          const room = this.io?.sockets.adapter.rooms.get(roomName);
          if (room) {
            for (const socketId of room) {
              if (socketId !== socket.id) {
                socket.emit('viewer-joined', { babyId, viewerSocketId: socketId });
                console.log(`[Socket.IO] Existing viewer ${socketId} notified to newly joined camera ${socket.id}`);
              }
            }
          }
        } else if (roomRole === 'viewer') {
          const cameraSocketId = this.activeCameras.get(babyId);
          if (cameraSocketId) {
            // Tell the camera to initiate connection with this viewer
            this.io?.to(cameraSocketId).emit('viewer-joined', { babyId, viewerSocketId: socket.id });
            socket.emit('camera-status', { babyId, status: 'online', cameraSocketId });
          } else {
            socket.emit('camera-status', { babyId, status: 'offline' });
          }
        }
      });

      socket.on('leave-room', (data: any) => {
        const babyId = typeof data === 'string' ? data : data?.babyId;
        if (!babyId || typeof babyId !== 'string') return;
        const roomName = `webrtc:baby:${babyId}`;
        socket.leave(roomName);
        console.log(`[Socket.IO] Socket ${socket.id} left WebRTC room ${roomName}`);
        
        const cameraSocketId = this.activeCameras.get(babyId);
        if (cameraSocketId) {
          if (cameraSocketId === socket.id) {
            this.activeCameras.delete(babyId);
            this.io?.to(roomName).emit('camera-status', { babyId, status: 'offline' });
          } else {
            this.io?.to(cameraSocketId).emit('viewer-left', { babyId, viewerSocketId: socket.id });
          }
        }
      });

      socket.on('offer', (data: any) => {
        if (!data || typeof data !== 'object') return;
        const { babyId, sdp, targetSocketId } = data;
        if (!babyId || typeof babyId !== 'string' || !isValidUuid(babyId)) return;
        if (!targetSocketId || typeof targetSocketId !== 'string') return;
        if (!sdp) return;

        const roomName = `webrtc:baby:${babyId}`;
        // WebRTC relay protection: sender must be in the exact baby room
        if (!socket.rooms.has(roomName)) {
          return;
        }

        // Target socket must also be in that exact room
        const targetSocket = this.io?.sockets.sockets.get(targetSocketId);
        if (!targetSocket || !targetSocket.rooms.has(roomName)) {
          return;
        }

        console.log('[Socket.IO] Offer authorized and relayed');
        targetSocket.emit('offer', {
          babyId,
          sdp,
          senderSocketId: socket.id,
        });
      });

      socket.on('answer', (data: any) => {
        if (!data || typeof data !== 'object') return;
        const { babyId, sdp, targetSocketId } = data;
        if (!babyId || typeof babyId !== 'string' || !isValidUuid(babyId)) return;
        if (!targetSocketId || typeof targetSocketId !== 'string') return;
        if (!sdp) return;

        const roomName = `webrtc:baby:${babyId}`;
        // WebRTC relay protection: sender must be in the exact baby room
        if (!socket.rooms.has(roomName)) {
          return;
        }

        // Target socket must also be in that exact room
        const targetSocket = this.io?.sockets.sockets.get(targetSocketId);
        if (!targetSocket || !targetSocket.rooms.has(roomName)) {
          return;
        }

        console.log('[Socket.IO] Answer authorized and relayed');
        targetSocket.emit('answer', {
          babyId,
          sdp,
          senderSocketId: socket.id,
        });
      });

      socket.on('ice-candidate', (data: any) => {
        if (!data || typeof data !== 'object') return;
        const { babyId, candidate, targetSocketId } = data;
        if (!babyId || typeof babyId !== 'string' || !isValidUuid(babyId)) return;
        if (!targetSocketId || typeof targetSocketId !== 'string') return;
        if (!candidate) return;

        const roomName = `webrtc:baby:${babyId}`;
        // WebRTC relay protection: sender must be in the exact baby room
        if (!socket.rooms.has(roomName)) {
          return;
        }

        // Target socket must also be in that exact room
        const targetSocket = this.io?.sockets.sockets.get(targetSocketId);
        if (!targetSocket || !targetSocket.rooms.has(roomName)) {
          return;
        }

        console.log('[Socket.IO] ICE candidate authorized and relayed');
        targetSocket.emit('ice-candidate', {
          babyId,
          candidate,
          senderSocketId: socket.id,
        });
      });

      socket.on('disconnecting', () => {
        for (const room of socket.rooms) {
          if (room.startsWith('webrtc:baby:')) {
            const babyId = room.replace('webrtc:baby:', '');
            const cameraSocketId = this.activeCameras.get(babyId);
            if (cameraSocketId) {
              if (cameraSocketId === socket.id) {
                this.activeCameras.delete(babyId);
                socket.to(room).emit('camera-status', { babyId, status: 'offline' });
                console.log(`[Socket.IO] Camera ${socket.id} disconnected. Baby ${babyId} stream is offline.`);
              } else {
                this.io?.to(cameraSocketId).emit('viewer-left', { babyId, viewerSocketId: socket.id });
                console.log(`[Socket.IO] Viewer ${socket.id} disconnected from baby ${babyId} stream.`);
              }
            }
          }
        }
      });

      // Emit online presence for caregiver to parent user room
      this.notifyCaregiverPresence(userId, 'online');

      socket.on('disconnect', (reason) => {
        console.log(`[Socket.IO] Socket ${socket.id} disconnected. Reason: ${reason}`);
        this.notifyCaregiverPresence(userId, 'offline');
      });
    });
  }

  private async notifyCaregiverPresence(caregiverId: string, status: 'online' | 'offline'): Promise<void> {
    if (!caregiverId || !this.io) return;
    try {
      const records = await (prisma as any).temporaryCaregiverPermission.findMany({
        where: { caregiverId, revoked: false },
        select: { parentId: true },
      });
      const parentIds = Array.from(new Set(records.map((r: any) => r.parentId)));
      const payload = {
        caregiverId,
        status,
        lastSeen: new Date().toISOString(),
      };
      for (const parentId of parentIds) {
        this.io.to(`user:${parentId}`).emit('caregiver:status_update', payload);
        this.io.to(`user:${parentId}`).emit('caregiver_status_update', payload);
      }
    } catch (_) {}
  }

  /**
   * Streams a telemetry packet in real-time only to clients in that baby's room.
   */
  public broadcastTelemetry(babyId: string, telemetry: any): void {
    if (!this.io) {
      console.warn('[Socket.IO] Server not initialized. Cannot broadcast telemetry.');
      return;
    }
    const roomName = `baby:${babyId}`;
    this.io.to(roomName).emit('telemetry:update', {
      babyId,
      telemetry,
    });
    console.log(`[Socket.IO] Broadcasted telemetry:update to room ${roomName}`);
  }

  /**
   * Streams alert pings immediately to all parent/caregiver app clients monitoring the baby.
   */
  public broadcastAlert(babyId: string, alert: any): void {
    if (!this.io) {
      console.warn('[Socket.IO] Server not initialized. Cannot broadcast alert.');
      return;
    }
    const roomName = `baby:${babyId}`;
    this.io.to(roomName).emit('alert:new', {
      babyId,
      alert,
    });
    console.log(`[Socket.IO] Broadcasted alert:new to room ${roomName}`);
  }

  /**
   * Streams device status updates to clients monitoring the baby.
   */
  public broadcastDeviceStatus(babyId: string, deviceId: string, status: string, battery?: number): void {
    if (!this.io) {
      console.warn('[Socket.IO] Server not initialized. Cannot broadcast device status.');
      return;
    }
    const roomName = `baby:${babyId}`;
    this.io.to(roomName).emit('device:status', {
      deviceId,
      babyId,
      status,
      lastSeen: new Date(),
      ...(battery !== undefined && { battery }),
    });
    console.log(`[Socket.IO] Broadcasted device:status (${status}) to room ${roomName}`);
  }

  /**
   * Helper: Resolves relational permissions for babies connected to a parent or caregiver.
   */
  /**
   * Helper: Resolves relational permissions for babies connected to a parent or caregiver.
   */
  private async fetchAuthorizedBabies(userId: string, role: string): Promise<string[]> {
    try {
      if (!isValidUuid(userId)) return [];

      if (role && role.toUpperCase() === 'ADMIN') {
        const babies = await prisma.baby.findMany({
          where: { deletedAt: null },
          select: { id: true },
        });
        return babies.map((b) => b.id.toString());
      }

      const now = new Date();
      const tempPerms = await (prisma as any).temporaryCaregiverPermission.findMany({
        where: {
          caregiverId: userId,
          status: 'ACTIVE',
          revoked: false,
          expiresAt: { gt: now },
        },
        select: { babyId: true },
      });
      const tempBabyIds = tempPerms.map((p: any) => p.babyId.toString());

      const babies = await prisma.baby.findMany({
        where: {
          deletedAt: null,
          OR: [
            { parentId: userId },
            {
              caregivers: {
                some: {
                  userId,
                  status: 'accepted',
                  accessLevel: { in: ['SECONDARY_PARENT', 'CO_PARENT', 'PERMANENT_CAREGIVER'] },
                },
              },
            },
          ],
        },
        select: { id: true },
      });

      const allIds = new Set(babies.map((b) => b.id.toString()));
      for (const bId of tempBabyIds) {
        const bExists = await prisma.baby.findFirst({
          where: { id: bId, deletedAt: null },
          select: { id: true },
        });
        if (bExists) {
          allIds.add(bId);
        }
      }
      return Array.from(allIds);
    } catch (e) {
      console.error('[Socket.IO] Error fetching authorized babies for user:', e);
      return [];
    }
  }

  public emitToUser(userId: string, event: string, payload: any): void {
    if (this.io) {
      const room = `user:${userId}`;
      console.log(`[Socket.IO] Emitting event '${event}' to room ${room}`);
      this.io.to(room).emit(event, payload);

      // If event is access_revoked, force disconnect socket connections for that user
      if (event === 'caregiver:access_revoked' || event === 'caregiver_access_revoked') {
        this.disconnectUserSockets(userId, 'Caregiver access revoked by parent');
      }
    }
  }

  public disconnectUserSockets(userId: string, reason: string): void {
    if (!this.io) return;
    for (const [_, socket] of this.io.sockets.sockets) {
      if (socket.data?.userId === userId) {
        console.log(`[Socket.IO] Force disconnecting socket ${socket.id} for user ${userId} (${reason})`);
        socket.emit('caregiver:access_revoked', { message: reason });
        for (const room of socket.rooms) {
          if (room.startsWith('baby:') || room.startsWith('webrtc:baby:')) {
            socket.leave(room);
          }
        }
        socket.disconnect(true);
      }
    }
  }

  public getConnectedClientsCount(): number {
    return this.io ? this.io.sockets.sockets.size : 0;
  }

  public async isUserAuthorized(
    userId: string,
    babyId: string,
    capability?: string,
    role?: string
  ): Promise<boolean> {
    if (!role && userId && isValidUuid(userId)) {
      try {
        const u = await prisma.user.findUnique({
          where: { id: userId },
          select: { role: true },
        });
        role = u?.role;
      } catch (_) {}
    }
    return resolveBabyAccess(userId, role, babyId, capability);
  }

  /**
   * Background periodic worker to check and kick out sockets with expired permissions (Requirement 7).
   */
  private startPermissionExpirationWorker(): void {
    const timer = setInterval(async () => {
      if (!this.io) return;
      try {
        const now = new Date();
        for (const [_, socket] of this.io.sockets.sockets) {
          const userId = socket.data?.userId;
          const role = socket.data?.role;
          if (userId && role === 'CAREGIVER') {
            const isAuth = await (prisma as any).temporaryCaregiverPermission.findFirst({
              where: {
                caregiverId: userId,
                status: 'ACTIVE',
                revoked: false,
                expiresAt: { gt: now },
              },
            });
            const isBaseCaregiver = await prisma.caregiver.findFirst({
              where: { userId, status: 'accepted' },
            });

            if (!isAuth && !isBaseCaregiver) {
              const expiredResult = await (prisma as any).temporaryCaregiverPermission.updateMany({
                where: {
                  caregiverId: userId,
                  status: 'ACTIVE',
                  revoked: false,
                  expiresAt: { lte: now },
                },
                data: { status: 'EXPIRED' },
              });

              const babyRooms = Array.from(socket.rooms).filter(
                (room) => room.startsWith('baby:') || room.startsWith('webrtc:baby:')
              );

              if (babyRooms.length > 0 || expiredResult.count > 0) {
                console.log(`[Socket.IO] Caregiver ${userId} temporary permission expired naturally. Removing baby room access.`);
                socket.emit('caregiver:access_expired', {
                  message: 'Your caregiver access has expired.',
                });
                for (const room of babyRooms) {
                  socket.leave(room);
                }
                socket.disconnect(true);
              }
            }
          }
        }
      } catch (err) {
        console.error('[Socket.IO] Permission expiration worker check error:', err);
      }
    }, 20000); // Check every 20 seconds

    if (timer.unref) {
      timer.unref();
    }
  }

  /**
   * Gracefully close Socket.IO server and clean up resources
   */
  public async close(): Promise<void> {
    if (this.io) {
      await new Promise<void>((resolve) => {
        this.io?.close(() => resolve());
      });
      console.log('[Socket.IO] WebSocket server closed gracefully.');
    }
  }
}
