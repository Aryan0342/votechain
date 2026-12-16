const { env } = require('../config/env');
const AppError = require('../utils/AppError');

const BREVO_URL = 'https://api.brevo.com/v3/smtp/email';

function escapeHtml(value) {
  return String(value).replace(
    /[&<>"']/g,
    (char) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char],
  );
}

/**
 * Sends emails through Brevo's HTTP API (hosts like Railway often block SMTP).
 */
class EmailService {
  isConfigured() {
    return Boolean(env.email.brevoApiKey && env.email.fromAddress);
  }

  /**
   * @param {{ to: string, name: string, code: string, minutes: number }} input
   */
  async sendVerificationCode({ to, name, code, minutes }) {
    if (!this.isConfigured()) {
      // Local development only: verification is off in production without a key.
      if (env.isProduction) throw new AppError('We could not send the email. Please try again in a few minutes.', 502);
      console.log(`[Email] No BREVO_API_KEY: the verification code for ${to} is ${code}`);
      return;
    }

    await this.send({
      to,
      name,
      subject: `${code} is your VoteChain code`,
      text:
        `Hello ${name},\n\nYour VoteChain verification code is ${code}. ` +
        `It works for ${minutes} minutes.\n\n` +
        'If you did not create a VoteChain account, ignore this email. Never share this code with anyone.\n',
      html: `<div style="font-family:Arial,sans-serif;max-width:480px;margin:0 auto;padding:24px;color:#1f2937">
  <h2 style="margin:0 0 16px">VoteChain</h2>
  <p>Hello ${escapeHtml(name)},</p>
  <p>Enter this code in the app to verify your email address:</p>
  <p style="font-size:32px;font-weight:bold;letter-spacing:8px;text-align:center;background:#f3f4f6;border-radius:8px;padding:16px;margin:24px 0">${code}</p>
  <p>It works for ${minutes} minutes. Never share it with anyone.</p>
  <p style="color:#6b7280;font-size:13px">If you did not create a VoteChain account, ignore this email.</p>
</div>`,
    });
  }

  async send({ to, name, subject, text, html }) {
    try {
      const response = await fetch(BREVO_URL, {
        method: 'POST',
        headers: {
          'api-key': env.email.brevoApiKey,
          'content-type': 'application/json',
          accept: 'application/json',
        },
        body: JSON.stringify({
          sender: { email: env.email.fromAddress, name: env.email.fromName },
          to: [{ email: to, name }],
          subject,
          textContent: text,
          htmlContent: html,
        }),
        signal: AbortSignal.timeout(10000),
      });
      if (!response.ok) {
        const detail = await response.text().catch(() => '');
        throw new Error(`Brevo answered ${response.status}: ${detail.slice(0, 300)}`);
      }
    } catch (error) {
      console.error('[Email] Sending failed:', error.message);
      throw new AppError('We could not send the email. Please try again in a few minutes.', 502);
    }
  }
}

module.exports = new EmailService();
