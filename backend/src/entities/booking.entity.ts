import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  OneToMany,
} from 'typeorm';
import { BookingStatus } from '../common/enums';
import { User } from './user.entity';
import { Package } from './package.entity';
import { Office } from './office.entity';
import { BookingDocument } from './booking-document.entity';

@Entity('bookings')
export class Booking {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  userId: string;

  @ManyToOne(() => User, (u) => u.bookings, { eager: true })
  user: User;

  @Column()
  packageId: string;

  @ManyToOne(() => Package, (p) => p.bookings, { eager: true })
  package: Package;

  @Column()
  officeId: string;

  @ManyToOne(() => Office, (o) => o.bookings)
  office: Office;

  @Column({ type: 'enum', enum: BookingStatus, default: BookingStatus.PENDING })
  status: BookingStatus;

  @Column({ type: 'int', default: 1 })
  pilgrimsCount: number;

  @Column({ type: 'decimal', precision: 12, scale: 2 })
  totalPrice: number;

  @Column({ type: 'text', nullable: true })
  notes: string;

  @Column({ type: 'text', nullable: true })
  rejectionReason: string;

  @Column({ nullable: true })
  invoiceNumber: string;

  @Column({ type: 'text', nullable: true })
  invoiceHtml: string;

  @Column({ type: 'date', nullable: true })
  travelDate: string;

  @Column({ type: 'date', nullable: true })
  returnDate: string;

  @OneToMany(() => BookingDocument, (d) => d.booking, { eager: true, cascade: true })
  documents: BookingDocument[];

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
