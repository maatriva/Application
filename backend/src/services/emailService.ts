import { Logger } from '../utils/logger';

export interface EmailProvider {
  sendPasswordResetEmail(to: string, resetToken: string): Promise<void>;
}

export class ConsoleEmailProvider implements EmailProvider {
  public lastSentEmail: { to: string; resetToken: string; sentAt: Date } | null = null;

  public async sendPasswordResetEmail(to: string, resetToken: string): Promise<void> {
    this.lastSentEmail = { to, resetToken, sentAt: new Date() };
    Logger.info(`[EmailService] Password reset email sent to: ${to} (token preview: ${resetToken.substring(0, 8)}...)`);
  }
}

export class EmailService {
  private static instance: EmailService | null = null;
  private provider: EmailProvider;

  public static getInstance(): EmailService {
    if (!EmailService.instance) {
      EmailService.instance = new EmailService();
    }
    return EmailService.instance;
  }

  constructor(provider?: EmailProvider) {
    this.provider = provider || new ConsoleEmailProvider();
  }

  public setProvider(provider: EmailProvider): void {
    this.provider = provider;
  }

  public getProvider(): EmailProvider {
    return this.provider;
  }

  public async sendPasswordResetEmail(to: string, resetToken: string): Promise<void> {
    await this.provider.sendPasswordResetEmail(to, resetToken);
  }
}
