import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { Message } from '../../entities/message.entity';
import { User } from '../../entities/user.entity';
import { Office } from '../../entities/office.entity';
import { NotificationsService } from '../notifications/notifications.service';
import { NotificationType } from '../../common/enums';

@Injectable()
export class MessagesService {
  constructor(
    @InjectRepository(Message) private messages: Repository<Message>,
    @InjectRepository(User) private users: Repository<User>,
    @InjectRepository(Office) private offices: Repository<Office>,
    private notifications: NotificationsService,
  ) {}

  async send(senderId: string, receiverId: string, content: string, bookingId?: string) {
    const msg = await this.messages.save(
      this.messages.create({ senderId, receiverId, content, bookingId }),
    );
    await this.notifications.create(
      receiverId,
      'رسالة جديدة',
      content.slice(0, 120),
      NotificationType.MESSAGE,
      { messageId: msg.id, bookingId, senderId },
    );
    return msg;
  }

  thread(userId: string, otherId: string) {
    return this.messages
      .createQueryBuilder('m')
      .leftJoinAndSelect('m.sender', 'sender')
      .where(
        '(m.senderId = :userId AND m.receiverId = :otherId) OR (m.senderId = :otherId AND m.receiverId = :userId)',
        { userId, otherId },
      )
      .orderBy('m.createdAt', 'ASC')
      .getMany();
  }

  async markRead(userId: string, otherId: string) {
    await this.messages.update({ senderId: otherId, receiverId: userId, read: false }, { read: true });
    return { ok: true };
  }

  inbox(userId: string) {
    return this.messages
      .createQueryBuilder('m')
      .where('m.senderId = :userId OR m.receiverId = :userId', { userId })
      .orderBy('m.createdAt', 'DESC')
      .getMany();
  }

  async conversations(userId: string) {
    const rows = await this.messages.find({
      where: [{ senderId: userId }, { receiverId: userId }],
      order: { createdAt: 'DESC' },
    });
    const latest = new Map<string, Message>();
    const unread = new Map<string, number>();
    for (const m of rows) {
      const otherId = m.senderId === userId ? m.receiverId : m.senderId;
      if (!latest.has(otherId)) latest.set(otherId, m);
      if (!m.read && m.receiverId === userId) unread.set(otherId, (unread.get(otherId) || 0) + 1);
    }
    const ids = [...latest.keys()];
    if (!ids.length) return [];
    const people = await this.users.find({ where: { id: In(ids) } });
    const officeIds = people.map((p) => p.officeId).filter(Boolean);
    const offices = officeIds.length ? await this.offices.find({ where: { id: In(officeIds) } }) : [];
    const officesByOwner = await this.offices.find({ where: { ownerId: In(ids) } });
    const officeById = new Map(offices.map((o) => [o.id, o]));
    const officeByOwner = new Map(officesByOwner.map((o) => [o.ownerId, o]));
    return ids.map((id) => {
      const person = people.find((p) => p.id === id);
      const office = (person?.officeId ? officeById.get(person.officeId) : undefined) || officeByOwner.get(id);
      const last = latest.get(id)!;
      const { password: _p, ...safe } = (person || {}) as User & { password?: string };
      return {
        otherUserId: id,
        user: person ? safe : { id, fullName: 'مستخدم' },
        officeName: office?.name || null,
        lastMessage: last.content,
        lastAt: last.createdAt,
        unread: unread.get(id) || 0,
      };
    });
  }
}
