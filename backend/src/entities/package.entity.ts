import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  ManyToMany,
  JoinTable,
  OneToMany,
} from 'typeorm';
import { PackageStatus, TripType } from '../common/enums';
import { Office } from './office.entity';
import { Category } from './category.entity';
import { Hotel } from './hotel.entity';
import { Flight } from './flight.entity';
import { Booking } from './booking.entity';

@Entity('packages')
export class Package {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  officeId: string;

  @ManyToOne(() => Office, (o) => o.packages, { onDelete: 'CASCADE' })
  office: Office;

  @Column({ nullable: true })
  categoryId: string;

  @ManyToOne(() => Category, (c) => c.packages, { nullable: true })
  category: Category;

  @Column()
  title: string;

  @Column({ type: 'text' })
  description: string;

  @Column({ type: 'enum', enum: TripType })
  type: TripType;

  @Column({ type: 'decimal', precision: 12, scale: 2 })
  price: number;

  @Column({ type: 'int' })
  durationDays: number;

  @Column({ type: 'int', default: 0 })
  availableSlots: number;

  @Column({ type: 'date' })
  startDate: string;

  @Column({ type: 'date' })
  endDate: string;

  @Column({ type: 'simple-json', nullable: true })
  includes: string[];

  @Column({ type: 'simple-json', nullable: true })
  images: string[];

  @Column({ type: 'enum', enum: PackageStatus, default: PackageStatus.DRAFT })
  status: PackageStatus;

  @ManyToMany(() => Hotel, (h) => h.packages, { eager: true })
  @JoinTable({ name: 'package_hotels' })
  hotels: Hotel[];

  @ManyToMany(() => Flight, (f) => f.packages, { eager: true })
  @JoinTable({ name: 'package_flights' })
  flights: Flight[];

  @OneToMany(() => Booking, (b) => b.package)
  bookings: Booking[];

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
