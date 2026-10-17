export enum UserRole {
  USER = 'USER',
  OFFICE = 'OFFICE',
  ADMIN = 'ADMIN',
}

export enum AccountStatus {
  ACTIVE = 'ACTIVE',
  SUSPENDED = 'SUSPENDED',
}

export enum OfficeStatus {
  PENDING = 'PENDING',
  APPROVED = 'APPROVED',
  REJECTED = 'REJECTED',
  SUSPENDED = 'SUSPENDED',
}

export enum TripType {
  HAJJ = 'HAJJ',
  UMRAH = 'UMRAH',
}

export enum PackageStatus {
  DRAFT = 'DRAFT',
  PUBLISHED = 'PUBLISHED',
  ARCHIVED = 'ARCHIVED',
}

export enum BookingStatus {
  PENDING = 'PENDING',
  ACCEPTED = 'ACCEPTED',
  REJECTED = 'REJECTED',
  CONFIRMED = 'CONFIRMED',
  INVOICED = 'INVOICED',
  COMPLETED = 'COMPLETED',
  CANCELLED = 'CANCELLED',
}

export enum HotelCity {
  MAKKAH = 'MAKKAH',
  MADINAH = 'MADINAH',
  JEDDAH = 'JEDDAH',
  OTHER = 'OTHER',
}

export enum PlaceKind {
  HOTEL = 'HOTEL',
  RESTAURANT = 'RESTAURANT',
  TRANSPORT = 'TRANSPORT',
  CAMP = 'CAMP',
  SHOP = 'SHOP',
  OTHER = 'OTHER',
}

export enum FlightClass {
  ECONOMY = 'ECONOMY',
  BUSINESS = 'BUSINESS',
}

export enum NotificationType {
  BOOKING = 'BOOKING',
  OFFICE = 'OFFICE',
  SYSTEM = 'SYSTEM',
  MESSAGE = 'MESSAGE',
  CHAT = 'CHAT',
}
