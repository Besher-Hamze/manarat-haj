import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  ManyToMany,
} from 'typeorm';
import { FlightClass } from '../common/enums';
import { Office } from './office.entity';
import { Package } from './package.entity';

@Entity('flights')
export class Flight {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  officeId: string;

  @ManyToOne(() => Office, (o) => o.flights, { onDelete: 'CASCADE' })
  office: Office;

  @Column()
  airline: string;

  @Column()
  flightNumber: string;

  @Column()
  departureAirport: string;

  @Column()
  arrivalAirport: string;

  @Column({ type: 'timestamptz' })
  departureTime: Date;

  @Column({ type: 'timestamptz' })
  arrivalTime: Date;

  @Column({ type: 'decimal', precision: 12, scale: 2, default: 0 })
  price: number;

  @Column({ type: 'enum', enum: FlightClass, default: FlightClass.ECONOMY })
  flightClass: FlightClass;

  @Column({ type: 'int', default: 0 })
  availableSeats: number;

  @ManyToMany(() => Package, (p) => p.flights)
  packages: Package[];

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
