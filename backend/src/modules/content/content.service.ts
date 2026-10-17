import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Content } from '../../entities/content.entity';

@Injectable()
export class ContentService {
  constructor(@InjectRepository(Content) private items: Repository<Content>) {}

  findAll() {
    return this.items.find({ order: { createdAt: 'DESC' } });
  }

  published() {
    return this.items.find({ where: { isPublished: true }, order: { createdAt: 'DESC' } });
  }

  async findByKey(key: string) {
    const item = await this.items.findOne({ where: { key } });
    if (!item) throw new NotFoundException();
    return item;
  }

  create(data: Partial<Content>) {
    return this.items.save(this.items.create(data));
  }

  async update(id: string, data: Partial<Content>) {
    const item = await this.items.findOne({ where: { id } });
    if (!item) throw new NotFoundException();
    Object.assign(item, data);
    return this.items.save(item);
  }

  async remove(id: string) {
    await this.items.delete(id);
    return { ok: true };
  }
}
