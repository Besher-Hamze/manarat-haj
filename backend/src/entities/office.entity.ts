import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  JoinColumn,
  OneToMany,
} from 'typeorm';
import { OfficeStatus } from '../common/enums';
import { User } from './user.entity';
import { Package } from './package.entity';
import { Hotel } from './hotel.entity';
import { Flight } from './flight.entity';
import { Booking } from './booking.entity';
import { Review } from './review.entity';

@Entity('offices')
export class Office {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  name: string;

  @Column({ unique: true })
  commercialRegister: string;

  @Column({ unique: true })
  licenseNumber: string;

  @Column()
  email: string;

  @Column()
  phone: string;

  @Column()
  city: string;

  @Column()
  address: string;

  @Column({ type: 'text', nullable: true })
  description: string;

  @Column({ nullable: true })
  logoUrl: string;

  @Column({ type: 'enum', enum: OfficeStatus, default: OfficeStatus.PENDING })
  status: OfficeStatus;

  @Column({ type: 'text', nullable: true })
  rejectionReason: string;

  @Column()
  ownerId: string;

  @ManyToOne(() => User, { eager: false })
  @JoinColumn({ name: 'ownerId' })
  owner: User;

  @OneToMany(() => Package, (p) => p.office)
  packages: Package[];

  @OneToMany(() => Hotel, (h) => h.office)
  hotels: Hotel[];

  @OneToMany(() => Flight, (f) => f.office)
  flights: Flight[];

  @OneToMany(() => Booking, (b) => b.office)
  bookings: Booking[];

  @OneToMany(() => Review, (r) => r.office)
  reviews: Review[];

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
