import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, UpdateDateColumn } from 'typeorm';

@Entity('contents')
export class Content {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ unique: true })
  key: string;

  @Column()
  titleAr: string;

  @Column()
  titleEn: string;

  @Column({ type: 'text' })
  bodyAr: string;

  @Column({ type: 'text' })
  bodyEn: string;

  @Column({ default: 'PAGE' })
  type: string;

  @Column({ default: true })
  isPublished: boolean;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
