import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  ManyToMany,
} from 'typeorm';
import { HotelCity } from '../common/enums';
import { Office } from './office.entity';
import { Package } from './package.entity';

@Entity('hotels')
export class Hotel {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  officeId: string;

  @ManyToOne(() => Office, (o) => o.hotels, { onDelete: 'CASCADE' })
  office: Office;

  @Column()
  name: string;

  @Column({ type: 'varchar', length: 32, default: 'HOTEL' })
  kind: string;

  @Column({ type: 'enum', enum: HotelCity, default: HotelCity.MAKKAH })
  city: HotelCity;

  @Column({ type: 'int', default: 3 })
  stars: number;

  @Column()
  address: string;

  @Column({ type: 'text', nullable: true })
  description: string;

  @Column({ type: 'int', default: 0 })
  roomsCount: number;

  @Column({ type: 'int', default: 0 })
  availableRooms: number;

  @Column({ type: 'decimal', precision: 12, scale: 2 })
  pricePerNight: number;

  @Column({ type: 'int', default: 2 })
  personsPerRoom: number;

  @Column({ type: 'simple-json', nullable: true })
  amenities: string[];

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  latitude: number;

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  longitude: number;

  @Column({ type: 'int', nullable: true })
  distanceToHaramMeters: number;

  @Column({ type: 'simple-json', nullable: true })
  images: string[];

  @ManyToMany(() => Package, (p) => p.hotels)
  packages: Package[];

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
