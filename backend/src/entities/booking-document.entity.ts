import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
} from 'typeorm';
import { Booking } from './booking.entity';

@Entity('booking_documents')
export class BookingDocument {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  bookingId: string;

  @ManyToOne(() => Booking, (b) => b.documents, { onDelete: 'CASCADE' })
  booking: Booking;

  @Column()
  name: string;

  @Column()
  url: string;

  @Column({ default: 'GENERAL' })
  type: string;

  @CreateDateColumn()
  createdAt: Date;
}
