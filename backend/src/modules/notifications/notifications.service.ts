import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { Notification } from '../../entities/notification.entity';
import { User } from '../../entities/user.entity';
import { NotificationType } from '../../common/enums';

@Injectable()
export class NotificationsService {
  constructor(
    @InjectRepository(Notification) private items: Repository<Notification>,
    @InjectRepository(User) private users: Repository<User>,
  ) {}

  async create(
    userId: string,
    title: string,
    body: string,
    type: NotificationType = NotificationType.SYSTEM,
    data?: Record<string, unknown>,
  ) {
    const n = this.items.create({ userId, title, body, type, data });
    return this.items.save(n);
  }

  async createForOfficeStaff(
    officeId: string,
    title: string,
    body: string,
    type: NotificationType,
    data?: Record<string, unknown>,
  ) {
    const staff = await this.users.find({ where: { officeId } });
    return Promise.all(staff.map((u) => this.create(u.id, title, body, type, data)));
  }

  mine(userId: string) {
    return this.items.find({ where: { userId }, order: { createdAt: 'DESC' } });
  }

  async markRead(id: string, userId: string) {
    const n = await this.items.findOne({ where: { id } });
    if (!n) throw new NotFoundException();
    if (n.userId !== userId) throw new ForbiddenException();
    n.read = true;
    return this.items.save(n);
  }

  async markAllRead(userId: string) {
    await this.items.update({ userId, read: false }, { read: true });
    return { ok: true };
  }

  async broadcast(userIds: string[], title: string, body: string, type = NotificationType.SYSTEM) {
    const ids = userIds.length ? userIds : (await this.users.find()).map((u) => u.id);
    return Promise.all(ids.map((id) => this.create(id, title, body, type)));
  }

  unreadCount(userId: string) {
    return this.items.count({ where: { userId, read: false } });
  }
}
