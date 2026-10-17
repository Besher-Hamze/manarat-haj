import { Injectable } from '@nestjs/common';
import { User } from '../../entities/user.entity';

/** Placeholder for Firebase Cloud Messaging. Plug in a server key to push to mobile devices. */
@Injectable()
export class PushService {
  async send(user: User | null, title: string, body: string) {
    if (!user?.fcmToken) return;
    // Integrate FCM HTTP v1 here using the stored device token.
    void title;
    void body;
  }
}
