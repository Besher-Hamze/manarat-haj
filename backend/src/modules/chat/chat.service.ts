import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class ChatService {
  constructor(private config: ConfigService) {}

  async ask(question: string, userId?: string) {
    const base = this.config.get('AI_SERVICE_URL', 'http://localhost:8000');
    try {
      const res = await fetch(`${base}/ask`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ question, user_id: userId }),
      });
      if (!res.ok) {
        const text = await res.text();
        return {
          answer: 'تعذر الاتصال بالمساعد الذكي حالياً. حاول لاحقاً.',
          sources: [],
          error: text,
        };
      }
      return res.json();
    } catch {
      return {
        answer:
          'خدمة المساعد الذكي غير متاحة الآن. تأكد من تشغيل خدمة الذكاء الاصطناعي على المنفذ 8000.',
        sources: [],
      };
    }
  }
}
