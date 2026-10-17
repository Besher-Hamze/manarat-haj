import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  OneToMany,
} from 'typeorm';
import { TripType } from '../common/enums';
import { Package } from './package.entity';

@Entity('categories')
export class Category {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  nameAr: string;

  @Column()
  nameEn: string;

  @Column({ unique: true })
  slug: string;

  @Column({ type: 'enum', enum: TripType })
  type: TripType;

  @Column({ type: 'text', nullable: true })
  description: string;

  @Column({ default: true })
  isActive: boolean;

  @OneToMany(() => Package, (p) => p.category)
  packages: Package[];

  @CreateDateColumn()
  createdAt: Date;
}
