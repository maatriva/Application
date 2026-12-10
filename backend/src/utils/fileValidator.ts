import FileType from 'file-type';
import fs from 'fs';

export interface ValidatedFileResult {
  isValid: boolean;
  detectedExt?: string;
  detectedMime?: string;
  error?: string;
}

const ALLOWED_AUDIO_EXTENSIONS = new Set(['mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac', 'webm', '3gp']);
const ALLOWED_AUDIO_MIMES = new Set([
  'audio/mpeg',
  'audio/mp3',
  'audio/wav',
  'audio/x-wav',
  'audio/wave',
  'audio/vnd.wave',
  'audio/mp4',
  'audio/x-m4a',
  'audio/aac',
  'audio/ogg',
  'audio/flac',
  'audio/x-flac',
  'audio/webm',
  'audio/3gpp',
  'video/webm', // WebM audio-only containers often carry video/webm MIME
]);

/**
 * Checks fallback magic byte patterns for raw audio streams (e.g. MP3 frames without ID3 headers)
 */
function checkRawAudioMagicBytes(buffer: Buffer): { ext: string; mime: string } | null {
  if (buffer.length < 4) return null;

  // 1. ID3v2 tag (MP3 with ID3 metadata)
  if (buffer[0] === 0x49 && buffer[1] === 0x44 && buffer[2] === 0x33) {
    return { ext: 'mp3', mime: 'audio/mpeg' };
  }

  // 2. MP3 frame sync without ID3: 11 bits set to 1 (0xFF followed by 0xFB, 0xF3, 0xF2, 0xFA, etc.)
  if (buffer[0] === 0xff && (buffer[1] & 0xe0) === 0xe0) {
    return { ext: 'mp3', mime: 'audio/mpeg' };
  }

  // 3. RIFF WAVE (WAV files)
  if (
    buffer[0] === 0x52 && buffer[1] === 0x49 && buffer[2] === 0x46 && buffer[3] === 0x46 &&
    buffer.length >= 12 &&
    buffer[8] === 0x57 && buffer[9] === 0x41 && buffer[10] === 0x56 && buffer[11] === 0x45
  ) {
    return { ext: 'wav', mime: 'audio/wav' };
  }

  // 4. Ogg container (OggS)
  if (buffer[0] === 0x4f && buffer[1] === 0x67 && buffer[2] === 0x67 && buffer[3] === 0x53) {
    return { ext: 'ogg', mime: 'audio/ogg' };
  }

  // 5. FLAC (fLaC)
  if (buffer[0] === 0x66 && buffer[1] === 0x4c && buffer[2] === 0x61 && buffer[3] === 0x43) {
    return { ext: 'flac', mime: 'audio/flac' };
  }

  // 6. Matroska / WebM (\x1A\x45\xDF\xA3)
  if (buffer[0] === 0x1a && buffer[1] === 0x45 && buffer[2] === 0xdf && buffer[3] === 0xa3) {
    return { ext: 'webm', mime: 'audio/webm' };
  }

  // 7. MP4 / M4A (ftyp box at offset 4)
  if (
    buffer.length >= 8 &&
    buffer[4] === 0x66 && buffer[5] === 0x74 && buffer[6] === 0x79 && buffer[7] === 0x70
  ) {
    return { ext: 'm4a', mime: 'audio/mp4' };
  }

  return null;
}

/**
 * Validates file buffer using cryptographic magic bytes.
 * Never relies on client-supplied file extension or MIME headers alone.
 */
export async function validateAudioBuffer(buffer: Buffer): Promise<ValidatedFileResult> {
  if (!buffer || buffer.length === 0) {
    return { isValid: false, error: 'Empty file payload.' };
  }

  // 1. Check with file-type library
  const fileTypeResult = await FileType.fromBuffer(buffer);

  if (fileTypeResult) {
    const ext = fileTypeResult.ext.toLowerCase();
    const mime = fileTypeResult.mime.toLowerCase();

    if (ALLOWED_AUDIO_EXTENSIONS.has(ext) && ALLOWED_AUDIO_MIMES.has(mime)) {
      return { isValid: true, detectedExt: ext, detectedMime: mime };
    }

    return {
      isValid: false,
      detectedExt: ext,
      detectedMime: mime,
      error: `Detected file type '${ext}' (${mime}) is not an allowed audio format.`,
    };
  }

  // 2. Fallback to raw stream magic byte signatures
  const fallbackSignature = checkRawAudioMagicBytes(buffer);
  if (fallbackSignature) {
    return {
      isValid: true,
      detectedExt: fallbackSignature.ext,
      detectedMime: fallbackSignature.mime,
    };
  }

  return {
    isValid: false,
    error: 'File failed magic-byte verification. The file is not a valid audio recording.',
  };
}

/**
 * Validates a file on disk using magic bytes.
 */
export async function validateAudioFile(filePath: string): Promise<ValidatedFileResult> {
  if (!fs.existsSync(filePath)) {
    return { isValid: false, error: 'File does not exist on disk.' };
  }

  // Read the first 4KB of the file for header analysis
  const fd = fs.openSync(filePath, 'r');
  const buffer = Buffer.alloc(4096);
  const bytesRead = fs.readSync(fd, buffer, 0, 4096, 0);
  fs.closeSync(fd);

  return validateAudioBuffer(buffer.subarray(0, bytesRead));
}
