import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Category } from '../../entities/category.entity';

@Injectable()
export class CategoriesService {
  constructor(@InjectRepository(Category) private categories: Repository<Category>) {}

  findAll() {
    return this.categories.find({ order: { nameAr: 'ASC' } });
  }

  create(data: Partial<Category>) {
    return this.categories.save(this.categories.create(data));
  }

  async update(id: string, data: Partial<Category>) {
    const item = await this.categories.findOne({ where: { id } });
    if (!item) throw new NotFoundException();
    Object.assign(item, data);
    return this.categories.save(item);
  }

  async remove(id: string) {
    await this.categories.delete(id);
    return { ok: true };
  }
}
