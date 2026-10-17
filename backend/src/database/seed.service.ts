import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { User } from '../entities/user.entity';
import { Office } from '../entities/office.entity';
import { Category } from '../entities/category.entity';
import { Hotel } from '../entities/hotel.entity';
import { Flight } from '../entities/flight.entity';
import { Package } from '../entities/package.entity';
import { Content } from '../entities/content.entity';
import { Booking } from '../entities/booking.entity';
import {
  AccountStatus,
  BookingStatus,
  FlightClass,
  HotelCity,
  OfficeStatus,
  PackageStatus,
  TripType,
  UserRole,
} from '../common/enums';

@Injectable()
export class SeedService implements OnModuleInit {
  private readonly log = new Logger(SeedService.name);

  constructor(
    @InjectRepository(User) private users: Repository<User>,
    @InjectRepository(Office) private offices: Repository<Office>,
    @InjectRepository(Category) private categories: Repository<Category>,
    @InjectRepository(Hotel) private hotels: Repository<Hotel>,
    @InjectRepository(Flight) private flights: Repository<Flight>,
    @InjectRepository(Package) private packages: Repository<Package>,
    @InjectRepository(Content) private content: Repository<Content>,
    @InjectRepository(Booking) private bookings: Repository<Booking>,
  ) {}

  async onModuleInit() {
    const count = await this.users.count();
    if (count > 0) {
      this.log.log('Database already seeded');
      return;
    }
    await this.seed();
    this.log.log('Demo data seeded');
  }

  private async seed() {
    const password = await bcrypt.hash('Admin@123', 10);

    const admin = await this.users.save(
      this.users.create({
        email: 'admin@manarat.com',
        password,
        fullName: 'مدير النظام',
        phone: '0500000001',
        role: UserRole.ADMIN,
        status: AccountStatus.ACTIVE,
      }),
    );

    const pilgrim = await this.users.save(
      this.users.create({
        email: 'user@manarat.com',
        password,
        fullName: 'أحمد العبدالله',
        phone: '0500000002',
        role: UserRole.USER,
      }),
    );

    const officeOwner = await this.users.save(
      this.users.create({
        email: 'office@manarat.com',
        password,
        fullName: 'محمد النور',
        phone: '0500000003',
        role: UserRole.OFFICE,
      }),
    );

    const pendingOwner = await this.users.save(
      this.users.create({
        email: 'pending@manarat.com',
        password,
        fullName: 'خالد الراشد',
        phone: '0500000004',
        role: UserRole.OFFICE,
      }),
    );

    const office = await this.offices.save(
      this.offices.create({
        name: 'مكتب النور للحج والعمرة',
        commercialRegister: 'CR-1001',
        licenseNumber: 'LIC-7788',
        email: 'office@manarat.com',
        phone: '0112345678',
        city: 'الرياض',
        address: 'حي العليا، طريق الملك فهد',
        description: 'مكتب معتمد لتنظيم رحلات الحج والعمرة بخبرة تزيد عن 15 عاماً.',
        status: OfficeStatus.APPROVED,
        ownerId: officeOwner.id,
      }),
    );
    officeOwner.officeId = office.id;
    await this.users.save(officeOwner);

    const pendingOffice = await this.offices.save(
      this.offices.create({
        name: 'مكتب الرضا للعمرة',
        commercialRegister: 'CR-2002',
        licenseNumber: 'LIC-9900',
        email: 'pending@manarat.com',
        phone: '0123456789',
        city: 'جدة',
        address: 'حي الصفا',
        description: 'طلب انضمام جديد بانتظار المراجعة.',
        status: OfficeStatus.PENDING,
        ownerId: pendingOwner.id,
      }),
    );
    pendingOwner.officeId = pendingOffice.id;
    await this.users.save(pendingOwner);

    const hajjCat = await this.categories.save(
      this.categories.create({
        nameAr: 'حج اقتصادي',
        nameEn: 'Economy Hajj',
        slug: 'hajj-economy',
        type: TripType.HAJJ,
        description: 'باقات حج مناسبة التكلفة',
      }),
    );
    const umrahCat = await this.categories.save(
      this.categories.create({
        nameAr: 'عمرة رمضان',
        nameEn: 'Ramadan Umrah',
        slug: 'umrah-ramadan',
        type: TripType.UMRAH,
        description: 'باقات عمرة لشهر رمضان',
      }),
    );
    await this.categories.save(
      this.categories.create({
        nameAr: 'حج VIP',
        nameEn: 'VIP Hajj',
        slug: 'hajj-vip',
        type: TripType.HAJJ,
        description: 'باقات حج فاخرة',
      }),
    );

    const makkahHotel = await this.hotels.save(
      this.hotels.create({
        officeId: office.id,
        name: 'فندق الصفوة رويال أورشيد',
        city: HotelCity.MAKKAH,
        stars: 5,
        address: 'أجياد، مكة المكرمة',
        description: 'فندق مطل على الحرم المكي الشريف.',
        roomsCount: 80,
        availableRooms: 42,
        pricePerNight: 950,
        personsPerRoom: 3,
        amenities: ['إفطار', 'واي فاي', 'قريب من الحرم', 'مصعد'],
        latitude: 21.4201,
        longitude: 39.8262,
        distanceToHaramMeters: 250,
        images: [],
      }),
    );
    const madinahHotel = await this.hotels.save(
      this.hotels.create({
        officeId: office.id,
        name: 'فندق أنوار المدينة',
        city: HotelCity.MADINAH,
        stars: 4,
        address: 'المدينة المنورة، قرب المسجد النبوي',
        description: 'إقامة مريحة قرب المسجد النبوي.',
        roomsCount: 60,
        availableRooms: 30,
        pricePerNight: 620,
        personsPerRoom: 2,
        amenities: ['إفطار', 'نقل', 'واي فاي'],
        latitude: 24.4672,
        longitude: 39.6112,
        distanceToHaramMeters: 400,
        images: [],
        kind: 'HOTEL',
      }),
    );
    await this.hotels.save(
      this.hotels.create({
        officeId: office.id,
        name: 'مطعم البيك — أجياد',
        city: HotelCity.MAKKAH,
        kind: 'RESTAURANT',
        stars: 4,
        address: 'أجياد، مكة المكرمة',
        description: 'وجبات سريعة قريبة من السكن مع خيارات مناسبة للحجاج.',
        roomsCount: 0,
        availableRooms: 0,
        pricePerNight: 45,
        personsPerRoom: 0,
        amenities: ['وجبات سريعة', 'عائلي', 'قريب من الفندق'],
        latitude: 21.4198,
        longitude: 39.8255,
        distanceToHaramMeters: 500,
        images: [],
      }),
    );
    await this.hotels.save(
      this.hotels.create({
        officeId: office.id,
        name: 'نقل المشاعر المكيفة',
        city: HotelCity.MAKKAH,
        kind: 'TRANSPORT',
        stars: 5,
        address: 'موقف الحافلات — مكة',
        description: 'حافلات مكيفة بين مكة ومنى وعرفات ومزدلفة وفق جدول الباقة.',
        roomsCount: 0,
        availableRooms: 0,
        pricePerNight: 0,
        personsPerRoom: 0,
        amenities: ['مكيف', 'مرشد', 'مياه'],
        latitude: 21.4133,
        longitude: 39.8933,
        images: [],
      }),
    );

    const goFlight = await this.flights.save(
      this.flights.create({
        officeId: office.id,
        airline: 'الخطوط السعودية',
        flightNumber: 'SV1031',
        departureAirport: 'RUH',
        arrivalAirport: 'JED',
        departureTime: new Date('2026-05-10T08:30:00+03:00'),
        arrivalTime: new Date('2026-05-10T10:20:00+03:00'),
        price: 480,
        flightClass: FlightClass.ECONOMY,
        availableSeats: 120,
      }),
    );
    const returnFlight = await this.flights.save(
      this.flights.create({
        officeId: office.id,
        airline: 'الخطوط السعودية',
        flightNumber: 'SV1044',
        departureAirport: 'JED',
        arrivalAirport: 'RUH',
        departureTime: new Date('2026-05-20T18:00:00+03:00'),
        arrivalTime: new Date('2026-05-20T19:45:00+03:00'),
        price: 480,
        flightClass: FlightClass.ECONOMY,
        availableSeats: 120,
      }),
    );

    const umrahPkg = await this.packages.save(
      this.packages.create({
        officeId: office.id,
        categoryId: umrahCat.id,
        title: 'عمرة 10 أيام — مكة والمدينة',
        description:
          'باقة عمرة متكاملة تشمل الطيران، الإقامة في مكة والمدينة، والتنقلات بين المشاعر مع مرشد ديني.',
        type: TripType.UMRAH,
        price: 6900,
        durationDays: 10,
        availableSlots: 40,
        startDate: '2026-05-10',
        endDate: '2026-05-20',
        includes: ['طيران ذهاب وعودة', 'فندق 5 نجوم في مكة', 'فندق 4 نجوم في المدينة', 'تنقلات', 'مرشد'],
        images: [],
        status: PackageStatus.PUBLISHED,
        hotels: [makkahHotel, madinahHotel],
        flights: [goFlight, returnFlight],
      }),
    );

    await this.packages.save(
      this.packages.create({
        officeId: office.id,
        categoryId: hajjCat.id,
        title: 'حج اقتصادي 15 يوماً',
        description: 'باقة حج تشمل الإقامة في منى وعرفات ومزدلفة وفق الترتيبات الرسمية.',
        type: TripType.HAJJ,
        price: 18500,
        durationDays: 15,
        availableSlots: 25,
        startDate: '2026-06-01',
        endDate: '2026-06-16',
        includes: ['مخيمات منى', 'تنقلات المشاعر', 'وجبات', 'إشراف شرعي'],
        images: [],
        status: PackageStatus.PUBLISHED,
        hotels: [makkahHotel],
        flights: [goFlight, returnFlight],
      }),
    );

    await this.packages.save(
      this.packages.create({
        officeId: office.id,
        categoryId: umrahCat.id,
        title: 'عمرة VIP 7 أيام',
        description: 'إقامة فاخرة مشرفة على الحرم مع خدمات خاصة.',
        type: TripType.UMRAH,
        price: 12900,
        durationDays: 7,
        availableSlots: 12,
        startDate: '2026-04-01',
        endDate: '2026-04-08',
        includes: ['جناح مطل على الحرم', 'سائق خاص', 'وجبات فاخرة'],
        images: [],
        status: PackageStatus.PUBLISHED,
        hotels: [makkahHotel],
        flights: [goFlight],
      }),
    );

    await this.bookings.save(
      this.bookings.create({
        userId: pilgrim.id,
        packageId: umrahPkg.id,
        officeId: office.id,
        pilgrimsCount: 2,
        totalPrice: 13800,
        notes: 'غرفة مزدوجة إن أمكن',
        status: BookingStatus.PENDING,
        travelDate: umrahPkg.startDate,
        returnDate: umrahPkg.endDate,
      }),
    );

    await this.content.save([
      this.content.create({
        key: 'about',
        titleAr: 'عن منارة الحج والعمرة',
        titleEn: 'About Manarat',
        bodyAr: 'منصة وطنية ذكية لربط الحجاج والمعتمرين بالمكاتب المعتمدة.',
        bodyEn: 'A smart platform connecting pilgrims with licensed Hajj and Umrah offices.',
        type: 'PAGE',
      }),
      this.content.create({
        key: 'faq-ihram',
        titleAr: 'كيف أبدأ الإحرام؟',
        titleEn: 'How to start Ihram?',
        bodyAr: 'يبدأ الإحرام من الميقات مع النية والتلبية بعد الاغتسال ولبس ملابس الإحرام.',
        bodyEn: 'Ihram starts at the miqat with intention and talbiyah.',
        type: 'FAQ',
      }),
    ]);

    this.log.log(`Admin: admin@manarat.com / Admin@123`);
    this.log.log(`User: user@manarat.com / Admin@123`);
    this.log.log(`Office: office@manarat.com / Admin@123`);
    void admin;
  }
}
