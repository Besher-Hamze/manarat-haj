import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../../entities/user.entity';
import { AccountStatus } from '../../common/enums';

@Injectable()
export class UsersService {
  constructor(@InjectRepository(User) private users: Repository<User>) {}

  findAll() {
    return this.users.find({ order: { createdAt: 'DESC' } });
  }

  async findOne(id: string) {
    const user = await this.users.findOne({ where: { id } });
    if (!user) throw new NotFoundException('المستخدم غير موجود');
    const { password: _p, ...safe } = user;
    return safe;
  }

  async updateMe(id: string, data: Partial<User>) {
    const allowed = {
      fullName: data.fullName,
      phone: data.phone,
      avatarUrl: data.avatarUrl,
      fcmToken: data.fcmToken,
    };
    await this.users.update(id, allowed);
    return this.findOne(id);
  }

  async setStatus(id: string, status: AccountStatus) {
    await this.users.update(id, { status });
    return this.findOne(id);
  }
}
