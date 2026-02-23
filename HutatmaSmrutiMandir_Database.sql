-- =====================================================================
-- DATABASE: Hutatma Smruti Mandir Online Booking System
-- Target: SQL Server (T-SQL)
-- Description: Complete database schema with all data extracted from
--              the HTML portal files. Premises & Rent tables are COMBINED
--              into a single table as requested. No other changes.
-- =====================================================================

-- Create Database
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'HutatmaSmrutiMandir')
BEGIN
    CREATE DATABASE HutatmaSmrutiMandir;
END
GO

USE HutatmaSmrutiMandir;
GO

-- =====================================================================
-- 1. AdminUsers (from admin-login.html)
-- =====================================================================
IF OBJECT_ID('dbo.AdminUsers', 'U') IS NOT NULL DROP TABLE dbo.AdminUsers;
GO

CREATE TABLE dbo.AdminUsers (
    AdminId         INT IDENTITY(1,1) PRIMARY KEY,
    FullName        NVARCHAR(150)   NOT NULL,
    Email           NVARCHAR(200)   NOT NULL UNIQUE,
    PasswordHash    NVARCHAR(500)   NOT NULL,
    Role            NVARCHAR(50)    NOT NULL DEFAULT 'Admin',
    IsActive        BIT             NOT NULL DEFAULT 1,
    CreatedAt       DATETIME2       NOT NULL DEFAULT GETDATE(),
    UpdatedAt       DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO dbo.AdminUsers (FullName, Email, PasswordHash, Role, IsActive)
VALUES
('Admin', 'admin@solapurcorporation.gov.in', 'HASHED_PASSWORD_PLACEHOLDER', 'SuperAdmin', 1);
GO

-- =====================================================================
-- 2. PremisesAndRent (COMBINED from add-premises.html, add-rent.html,
--    add-premises-rent.html, booking.html, terms.html, rate-chart.html)
--    Premises fields + Rent fields merged into one table.
-- =====================================================================
IF OBJECT_ID('dbo.PremisesAndRent', 'U') IS NOT NULL DROP TABLE dbo.PremisesAndRent;
GO

CREATE TABLE dbo.PremisesAndRent (
    PremiseRentId       INT IDENTITY(1,1) PRIMARY KEY,

    -- Premise fields (from add-premises.html / add-premises-rent.html)
    PremiseName         NVARCHAR(200)   NOT NULL,
    PremiseType         NVARCHAR(50)    NOT NULL,          -- Hall, Room, Open Space, Gallery
    Capacity            INT             NOT NULL,
    BaseDailyRent       DECIMAL(12,2)   NOT NULL,          -- ₹ per day
    SecurityDeposit     DECIMAL(12,2)   NOT NULL DEFAULT 5000.00,
    PremiseStatus       NVARCHAR(20)    NOT NULL DEFAULT 'Active',  -- Active, Inactive
    PremiseAddress      NVARCHAR(500)   NULL,

    -- Rent fields (from add-rent.html / add-premises-rent.html)
    TimeSlot            NVARCHAR(50)    NOT NULL,          -- 09.00 am - 12.00 pm, 02.00 pm - 05.00 pm, 07.00 pm - 10.00 pm
    WeekdayRent         DECIMAL(12,2)   NOT NULL,
    WeekendHolidayRent  DECIMAL(12,2)   NOT NULL,
    CGST_Percent        DECIMAL(5,2)    NOT NULL DEFAULT 9.00,
    SGST_Percent        DECIMAL(5,2)    NOT NULL DEFAULT 9.00,
    EffectiveFrom       DATE            NOT NULL,
    Remarks             NVARCHAR(500)   NULL,

    CreatedAt           DATETIME2       NOT NULL DEFAULT GETDATE(),
    UpdatedAt           DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

-- Insert all 6 premises × 3 time slots = 18 rows with data from terms.html
-- Rates from terms.html:
--   Hutatma Smruti Mandir: ₹3,000/day
--   Official V.I.P Room: ₹3,500/day
--   Dining Hall: ₹2,500/day
--   Shubhrai Art Gallery: ₹2,200/day
--   Open Space in front of V.I.P Room: ₹2,800/day
--   Open Space for Vehicle Expo & Sell: ₹3,200/day
-- Weekend/Holiday: ₹500 extra per show
-- Security Deposit: ₹5,000
-- CGST: 9%, SGST: 9%
-- Capacity: Hutatma Smruti Mandir = 782 seats (from terms.html)

INSERT INTO dbo.PremisesAndRent
    (PremiseName, PremiseType, Capacity, BaseDailyRent, SecurityDeposit, PremiseStatus, PremiseAddress,
     TimeSlot, WeekdayRent, WeekendHolidayRent, CGST_Percent, SGST_Percent, EffectiveFrom, Remarks)
VALUES
-- Hutatma Smruti Mandir (Hall, 782 seats, ₹3000/day)
('Hutatma Smruti Mandir', 'Hall', 782, 3000.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '09.00 am - 12.00 pm', 3000.00, 3500.00, 9.00, 9.00, '2026-02-14', 'Fixed seating 782 seats; extra chairs not allowed'),
('Hutatma Smruti Mandir', 'Hall', 782, 3000.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '02.00 pm - 05.00 pm', 3000.00, 3500.00, 9.00, 9.00, '2026-02-14', 'Fixed seating 782 seats; extra chairs not allowed'),
('Hutatma Smruti Mandir', 'Hall', 782, 3000.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '07.00 pm - 10.00 pm', 3450.00, 3950.00, 9.00, 9.00, '2026-02-14', 'Evening slot: 15% additional multiplier applied'),

-- Official V.I.P Room (Room, ₹3500/day)
('Official V.I.P Room', 'Room', 50, 3500.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '09.00 am - 12.00 pm', 3500.00, 4000.00, 9.00, 9.00, '2026-02-14', NULL),
('Official V.I.P Room', 'Room', 50, 3500.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '02.00 pm - 05.00 pm', 3500.00, 4000.00, 9.00, 9.00, '2026-02-14', NULL),
('Official V.I.P Room', 'Room', 50, 3500.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '07.00 pm - 10.00 pm', 4025.00, 4525.00, 9.00, 9.00, '2026-02-14', 'Evening slot: 15% additional multiplier applied'),

-- Dining Hall (Hall, ₹2500/day)
('Dining Hall', 'Hall', 200, 2500.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '09.00 am - 12.00 pm', 2500.00, 3000.00, 9.00, 9.00, '2026-02-14', NULL),
('Dining Hall', 'Hall', 200, 2500.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '02.00 pm - 05.00 pm', 2500.00, 3000.00, 9.00, 9.00, '2026-02-14', NULL),
('Dining Hall', 'Hall', 200, 2500.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '07.00 pm - 10.00 pm', 2875.00, 3375.00, 9.00, 9.00, '2026-02-14', 'Evening slot: 15% additional multiplier applied'),

-- Shubhrai Art Gallery (Gallery, ₹2200/day)
('Shubhrai Art Gallery', 'Gallery', 100, 2200.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '09.00 am - 12.00 pm', 2200.00, 2700.00, 9.00, 9.00, '2026-02-14', NULL),
('Shubhrai Art Gallery', 'Gallery', 100, 2200.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '02.00 pm - 05.00 pm', 2200.00, 2700.00, 9.00, 9.00, '2026-02-14', NULL),
('Shubhrai Art Gallery', 'Gallery', 100, 2200.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '07.00 pm - 10.00 pm', 2530.00, 3030.00, 9.00, 9.00, '2026-02-14', 'Evening slot: 15% additional multiplier applied'),

-- Open Space in front of V.I.P Room (Open Space, ₹2800/day)
('Open Space in front of V.I.P Room', 'Open Space', 300, 2800.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '09.00 am - 12.00 pm', 2800.00, 3300.00, 9.00, 9.00, '2026-02-14', NULL),
('Open Space in front of V.I.P Room', 'Open Space', 300, 2800.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '02.00 pm - 05.00 pm', 2800.00, 3300.00, 9.00, 9.00, '2026-02-14', NULL),
('Open Space in front of V.I.P Room', 'Open Space', 300, 2800.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '07.00 pm - 10.00 pm', 3220.00, 3720.00, 9.00, 9.00, '2026-02-14', 'Evening slot: 15% additional multiplier applied'),

-- Open Space for Vehicle Expo & Sell (Open Space, ₹3200/day)
('Open Space for Vehicle Expo & Sell', 'Open Space', 500, 3200.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '09.00 am - 12.00 pm', 3200.00, 3700.00, 9.00, 9.00, '2026-02-14', NULL),
('Open Space for Vehicle Expo & Sell', 'Open Space', 500, 3200.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '02.00 pm - 05.00 pm', 3200.00, 3700.00, 9.00, 9.00, '2026-02-14', NULL),
('Open Space for Vehicle Expo & Sell', 'Open Space', 500, 3200.00, 5000.00, 'Active', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India',
 '07.00 pm - 10.00 pm', 3680.00, 4180.00, 9.00, 9.00, '2026-02-14', 'Evening slot: 15% additional multiplier applied');
GO

-- =====================================================================
-- 3. Holidays (from add-holidays.html)
-- =====================================================================
IF OBJECT_ID('dbo.Holidays', 'U') IS NOT NULL DROP TABLE dbo.Holidays;
GO

CREATE TABLE dbo.Holidays (
    HolidayId           INT IDENTITY(1,1) PRIMARY KEY,
    HolidayDate         DATE            NOT NULL,
    HolidayName         NVARCHAR(200)   NOT NULL,
    HolidayType         NVARCHAR(50)    NOT NULL,          -- National, State, Local, Special
    ApplicablePremise   NVARCHAR(200)   NOT NULL,          -- All, or specific premise name
    Duration            NVARCHAR(50)    NOT NULL,          -- Full Day, First Half, Second Half
    AdditionalCharge    DECIMAL(12,2)   NOT NULL DEFAULT 500.00,
    Notes               NVARCHAR(500)   NULL,
    CreatedAt           DATETIME2       NOT NULL DEFAULT GETDATE(),
    UpdatedAt           DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

-- Holiday Type values: National, State, Local, Special
-- Applicable Premise values: All, Hutatma Smruti Mandir, Official V.I.P Room, Dining Hall, Shubhrai Art Gallery
-- Duration values: Full Day, First Half, Second Half
-- Additional Charge: ₹500 extra per show (from terms.html)

INSERT INTO dbo.Holidays (HolidayDate, HolidayName, HolidayType, ApplicablePremise, Duration, AdditionalCharge, Notes)
VALUES
('2026-01-26', 'Republic Day',          'National', 'All', 'Full Day', 500.00, 'National holiday - ₹500 extra per show'),
('2026-03-14', 'Holi',                  'National', 'All', 'Full Day', 500.00, 'National holiday - ₹500 extra per show'),
('2026-04-14', 'Dr. Ambedkar Jayanti',  'National', 'All', 'Full Day', 500.00, 'National holiday - ₹500 extra per show'),
('2026-05-01', 'Maharashtra Day',       'State',    'All', 'Full Day', 500.00, 'State holiday - ₹500 extra per show'),
('2026-08-15', 'Independence Day',      'National', 'All', 'Full Day', 500.00, 'National holiday - ₹500 extra per show');
GO

-- =====================================================================
-- 4. Bookings (from booking.html, booking-status.html,
--    print-booking-details.html, admin-dashboard.html)
-- =====================================================================
IF OBJECT_ID('dbo.Bookings', 'U') IS NOT NULL DROP TABLE dbo.Bookings;
GO

CREATE TABLE dbo.Bookings (
    BookingId               INT IDENTITY(1,1) PRIMARY KEY,
    BookingCode             NVARCHAR(30)    NOT NULL UNIQUE,    -- e.g. BK-20260223-001
    ReceiptNumber           NVARCHAR(30)    NULL UNIQUE,

    -- Premise & Schedule (from booking.html)
    PremiseName             NVARCHAR(200)   NOT NULL,          -- FK reference to PremisesAndRent
    BookingDateFrom         DATE            NOT NULL,          -- min: 2026-02-14
    BookingDateTo           DATE            NOT NULL,          -- max: 2026-05-15
    TimeSlotMorning         BIT             NOT NULL DEFAULT 0, -- 09.00 am - 12.00 pm
    TimeSlotAfternoon       BIT             NOT NULL DEFAULT 0, -- 02.00 pm - 05.00 pm
    TimeSlotEvening         BIT             NOT NULL DEFAULT 0, -- 07.00 pm - 10.00 pm

    -- Applicant Name Details (from booking.html)
    ApplicantFirstName      NVARCHAR(100)   NOT NULL,
    ApplicantMiddleName     NVARCHAR(100)   NOT NULL,
    ApplicantLastName       NVARCHAR(100)   NOT NULL,

    -- Applicant Address (from booking.html)
    ApplicantAddress        NVARCHAR(500)   NOT NULL,

    -- Applicant Contact Details (from booking.html)
    MobileNumber            NVARCHAR(15)    NOT NULL,          -- 10-digit
    AlternateMobile         NVARCHAR(15)    NOT NULL,          -- 10-digit
    Email                   NVARCHAR(200)   NOT NULL,

    -- Function Details (from booking.html)
    FunctionNameType        NVARCHAR(50)    NOT NULL,          -- Marriage, Birthday, Engagement, Meeting, Other
    ExpectedGuests          INT             NULL,
    FunctionDetails         NVARCHAR(500)   NULL,

    -- Applicant ID Proof (from booking.html)
    IdProofType             NVARCHAR(50)    NOT NULL,          -- Aadhaar, PAN, Driving License, Passport
    IdProofDocumentPath     NVARCHAR(500)   NULL,              -- uploaded file path (.pdf,.jpg,.jpeg,.png)

    -- Bank Details for Deposit Refund (from booking.html)
    RefundBankName          NVARCHAR(200)   NOT NULL,
    RefundAccountName       NVARCHAR(200)   NOT NULL,
    RefundAccountNo         NVARCHAR(20)    NOT NULL,          -- 9-18 digits
    RefundIFSC              NVARCHAR(11)    NOT NULL,          -- format: XXXX0XXXXXX
    RefundBranchName        NVARCHAR(200)   NOT NULL,
    RefundMICRCode          NVARCHAR(9)     NOT NULL,          -- 9 digits

    -- Rent Calculation Summary (from booking.html booking summary)
    TotalDays               INT             NULL,
    BaseRent                DECIMAL(12,2)   NULL,
    HolidayCharges          DECIMAL(12,2)   NULL DEFAULT 0.00,
    DepositAmount           DECIMAL(12,2)   NULL DEFAULT 5000.00,
    CGST_Amount             DECIMAL(12,2)   NULL,
    SGST_Amount             DECIMAL(12,2)   NULL,
    FinalAmount             DECIMAL(12,2)   NULL,

    -- Booking Status (from admin-dashboard.html)
    BookingStatus           NVARCHAR(20)    NOT NULL DEFAULT 'Pending',  -- Pending, Accepted, Rejected
    AdminRemarks            NVARCHAR(300)   NULL,

    TransactionDate         DATETIME2       NULL,
    CreatedAt               DATETIME2       NOT NULL DEFAULT GETDATE(),
    UpdatedAt               DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

-- =====================================================================
-- 5. Payments (from admin-dashboard.html payment records section,
--    booking.html payment details)
-- =====================================================================
IF OBJECT_ID('dbo.Payments', 'U') IS NOT NULL DROP TABLE dbo.Payments;
GO

CREATE TABLE dbo.Payments (
    PaymentId           INT IDENTITY(1,1) PRIMARY KEY,
    BookingId           INT             NOT NULL,              -- FK to Bookings
    BookingCode         NVARCHAR(30)    NOT NULL,
    TransactionId       NVARCHAR(100)   NOT NULL,
    PaymentMode         NVARCHAR(50)    NOT NULL,              -- Bank Transfer, QR Code, Online
    Amount              DECIMAL(12,2)   NOT NULL,
    PaymentStatus       NVARCHAR(30)    NOT NULL DEFAULT 'Pending',  -- Pending, Success, Failed

    -- Payment Bank Details (from booking.html payment panel)
    PaymentBankName     NVARCHAR(200)   NULL DEFAULT 'State Bank of India',
    PaymentAccountName  NVARCHAR(200)   NULL DEFAULT 'Solapur Municipal Corporation',
    PaymentAccountNo    NVARCHAR(20)    NULL DEFAULT '123456789012',
    PaymentIFSC         NVARCHAR(11)    NULL DEFAULT 'SBIN0000456',
    PaymentBranch       NVARCHAR(200)   NULL DEFAULT 'Solapur Main',

    CreatedAt           DATETIME2       NOT NULL DEFAULT GETDATE(),
    UpdatedAt           DATETIME2       NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Payments_Bookings FOREIGN KEY (BookingId) REFERENCES dbo.Bookings(BookingId)
);
GO

-- =====================================================================
-- 6. BookingCancellations (from booking-cancel.html,
--    admin-dashboard.html cancellation records)
-- =====================================================================
IF OBJECT_ID('dbo.BookingCancellations', 'U') IS NOT NULL DROP TABLE dbo.BookingCancellations;
GO

CREATE TABLE dbo.BookingCancellations (
    CancellationId          INT IDENTITY(1,1) PRIMARY KEY,
    BookingId               INT             NOT NULL,          -- FK to Bookings
    ReceiptNumber           NVARCHAR(30)    NOT NULL,

    -- Booking details shown on cancellation form (from booking-cancel.html)
    ApplicantName           NVARCHAR(300)   NOT NULL,
    PremiseName             NVARCHAR(200)   NOT NULL,
    EventDate               NVARCHAR(100)   NOT NULL,
    TimeSlot                NVARCHAR(100)   NOT NULL,
    AmountPaid              DECIMAL(12,2)   NOT NULL,
    BookingStatus           NVARCHAR(30)    NOT NULL,

    -- OTP Verification (from booking-cancel.html)
    OTPVerified             BIT             NOT NULL DEFAULT 0,

    -- Refund Information (from booking-cancel.html refund section)
    CancellationDate        DATE            NOT NULL,
    RefundPercentage        DECIMAL(5,2)    NOT NULL,          -- 90, 80, 50, 0
    RefundAmount            DECIMAL(12,2)   NOT NULL,
    RefundProcessingTime    NVARCHAR(50)    NOT NULL DEFAULT '7-10 working days',

    -- Terms agreement
    AgreedToTerms           BIT             NOT NULL DEFAULT 0,

    -- Admin fields (from admin-dashboard.html cancellation detail)
    CancellationStatus      NVARCHAR(30)    NOT NULL DEFAULT 'Requested',  -- Requested, Approved, Rejected

    CreatedAt               DATETIME2       NOT NULL DEFAULT GETDATE(),
    UpdatedAt               DATETIME2       NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Cancellations_Bookings FOREIGN KEY (BookingId) REFERENCES dbo.Bookings(BookingId)
);
GO

-- =====================================================================
-- 7. Complaints (from complaint-registration.html,
--    complaint-status.html, admin-dashboard.html)
-- =====================================================================
IF OBJECT_ID('dbo.Complaints', 'U') IS NOT NULL DROP TABLE dbo.Complaints;
GO

CREATE TABLE dbo.Complaints (
    ComplaintId             INT IDENTITY(1,1) PRIMARY KEY,
    ComplaintCode           NVARCHAR(30)    NOT NULL UNIQUE,    -- e.g. CMP-240426-001

    -- Complaint Registration fields (from complaint-registration.html)
    ComplaintCategory       NVARCHAR(50)    NOT NULL,          -- Booking Related, Facility Issue, Refund & Payment, Cleanliness, Electrical, Other
    ComplaintSubject        NVARCHAR(300)   NOT NULL,
    ComplainantName         NVARCHAR(200)   NOT NULL,
    MobileNumber            NVARCHAR(15)    NOT NULL,          -- 10-digit
    Email                   NVARCHAR(200)   NOT NULL,
    LocationPremise         NVARCHAR(200)   NOT NULL,
    AddressExactSpot        NVARCHAR(500)   NOT NULL,          -- Main Entrance, Near Main Stage, Backstage Area, Dining Hall Corridor, Parking Area, Restroom Side, Power Room Side, Other Spot
    IssueDate               DATE            NOT NULL,
    IssueTime               TIME            NOT NULL,
    ComplaintDescription    NVARCHAR(MAX)   NOT NULL,

    -- Result fields (from complaint-registration.html result section)
    AssignedDepartment      NVARCHAR(200)   NULL,

    -- Status tracking (from complaint-status.html, admin-dashboard.html)
    ComplaintStatus         NVARCHAR(30)    NOT NULL DEFAULT 'Registered',  -- Open, Registered, In Progress, Resolved, Rejected, Closed
    AdminRemarks            NVARCHAR(300)   NULL,
    LastUpdatedOn           DATETIME2       NULL,

    CreatedAt               DATETIME2       NOT NULL DEFAULT GETDATE(),
    UpdatedAt               DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

-- =====================================================================
-- 8. DuplicateReceiptRequests (from duplicate-receipt.html)
-- =====================================================================
IF OBJECT_ID('dbo.DuplicateReceiptRequests', 'U') IS NOT NULL DROP TABLE dbo.DuplicateReceiptRequests;
GO

CREATE TABLE dbo.DuplicateReceiptRequests (
    RequestId               INT IDENTITY(1,1) PRIMARY KEY,
    BookingId               INT             NOT NULL,          -- FK to Bookings
    BookingCode             NVARCHAR(30)    NOT NULL,          -- e.g. BK-20260223-001
    MobileNumber            NVARCHAR(15)    NOT NULL,          -- 10-digit for verification

    -- Receipt details displayed (from duplicate-receipt.html)
    ReceiptNumber           NVARCHAR(30)    NULL,
    BookingDate             DATE            NULL,
    PremiseName             NVARCHAR(200)   NULL,
    EventDate               NVARCHAR(100)   NULL,
    TimeSlot                NVARCHAR(100)   NULL,
    CustomerName            NVARCHAR(300)   NULL,
    CustomerPhone           NVARCHAR(15)    NULL,
    CustomerEmail           NVARCHAR(200)   NULL,
    BaseRent                DECIMAL(12,2)   NULL,
    CGST_Amount             DECIMAL(12,2)   NULL,
    SGST_Amount             DECIMAL(12,2)   NULL,
    TotalAmount             DECIMAL(12,2)   NULL,
    PaymentStatus           NVARCHAR(30)    NULL,
    BookingStatus           NVARCHAR(30)    NULL,

    CreatedAt               DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

-- =====================================================================
-- 9. MigrationRecords (from migration.html)
-- =====================================================================
IF OBJECT_ID('dbo.MigrationRecords', 'U') IS NOT NULL DROP TABLE dbo.MigrationRecords;
GO

CREATE TABLE dbo.MigrationRecords (
    MigrationId             INT IDENTITY(1,1) PRIMARY KEY,
    LegacyBookingId         NVARCHAR(50)    NOT NULL,
    LegacyReceiptNumber     NVARCHAR(50)    NOT NULL,
    ApplicantName           NVARCHAR(200)   NOT NULL,
    ApplicantMobile         NVARCHAR(15)    NOT NULL,          -- 10-digit
    PremiseName             NVARCHAR(200)   NOT NULL,          -- Hutatma Smruti Mandir, Official V.I.P Room, Dining Hall, Shubhrai Art Gallery, Open Space in front of V.I.P Room, Open Space for Vehicle Expo & Sell
    TimeSlot                NVARCHAR(50)    NOT NULL,          -- 09.00 am - 12.00 pm, 02.00 pm - 05.00 pm, 07.00 pm - 10.00 pm
    DateFrom                DATE            NOT NULL,
    DateTo                  DATE            NOT NULL,
    AmountPaid              DECIMAL(12,2)   NOT NULL,
    TransactionId           NVARCHAR(100)   NOT NULL,
    BookingStatus           NVARCHAR(20)    NOT NULL,          -- Confirmed, Pending, Rejected
    MigrationNotes          NVARCHAR(500)   NULL,
    CreatedAt               DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

-- =====================================================================
-- 10. BookingHistory (from booking.html history table,
--     print-booking-details.html)
-- =====================================================================
IF OBJECT_ID('dbo.BookingHistory', 'U') IS NOT NULL DROP TABLE dbo.BookingHistory;
GO

CREATE TABLE dbo.BookingHistory (
    HistoryId               INT IDENTITY(1,1) PRIMARY KEY,
    BookingId               INT             NOT NULL,          -- FK to Bookings
    SrNo                    INT             NOT NULL,
    BookingDate             DATE            NOT NULL,
    PremiseBooked           NVARCHAR(200)   NOT NULL,
    TransactionDate         DATETIME2       NOT NULL,
    DateFrom                DATE            NOT NULL,
    DateTo                  DATE            NOT NULL,
    TimeSlot                NVARCHAR(100)   NOT NULL,
    CreatedAt               DATETIME2       NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_BookingHistory_Bookings FOREIGN KEY (BookingId) REFERENCES dbo.Bookings(BookingId)
);
GO

-- =====================================================================
-- 11. CancellationTerms (from terms.html - Refund Policy rules)
-- =====================================================================
IF OBJECT_ID('dbo.CancellationTerms', 'U') IS NOT NULL DROP TABLE dbo.CancellationTerms;
GO

CREATE TABLE dbo.CancellationTerms (
    TermId                  INT IDENTITY(1,1) PRIMARY KEY,
    TimePeriodBefore        NVARCHAR(100)   NOT NULL,
    RefundPercentage        DECIMAL(5,2)    NOT NULL,
    Description             NVARCHAR(500)   NOT NULL,
    IsActive                BIT             NOT NULL DEFAULT 1,
    CreatedAt               DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO dbo.CancellationTerms (TimePeriodBefore, RefundPercentage, Description)
VALUES
('2 months before event',      90.00, '90% refund of total amount paid'),
('1 month before event',       80.00, '80% refund of total amount paid'),
('7 days before event',        50.00, '50% refund of total amount paid'),
('Less than 7 days',            0.00, 'No rent refund - security deposit only');
GO

-- =====================================================================
-- 12. GeneralRulesAndCharges (from terms.html - all 10 rules)
-- =====================================================================
IF OBJECT_ID('dbo.GeneralRulesAndCharges', 'U') IS NOT NULL DROP TABLE dbo.GeneralRulesAndCharges;
GO

CREATE TABLE dbo.GeneralRulesAndCharges (
    RuleId                  INT IDENTITY(1,1) PRIMARY KEY,
    RuleNumber              INT             NOT NULL,
    RuleDescription         NVARCHAR(MAX)   NOT NULL,
    IsActive                BIT             NOT NULL DEFAULT 1,
    CreatedAt               DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO dbo.GeneralRulesAndCharges (RuleNumber, RuleDescription)
VALUES
(1,  'Booking can be done only through the official online portal and is allowed up to 90 days in advance.'),
(2,  'Booking is confirmed only after successful payment receipt generation and SMC verification.'),
(3,  'Hutatma Smruti Mandir has fixed seating capacity (782 seats); extra chairs are not allowed.'),
(4,  'Program use is limited to approved cultural, educational, and stage events as per municipal decision.'),
(5,  'Organizer must complete the program within allotted time and vacate on time.'),
(6,  'Hutatma Smruti Mandir: Rs.3,000/day, Official V.I.P Room: Rs.3,500/day, Dining Hall: Rs.2,500/day, Shubhrai Art Gallery: Rs.2,200/day.'),
(7,  'Open Space in front of V.I.P Room: Rs.2,800/day, Open Space for Vehicle Expo & Sell: Rs.3,200/day.'),
(8,  'Evening slot (07:00 PM - 10:00 PM): 15% additional slot multiplier; Variant B: Rs.500 additional/day.'),
(9,  'Weekend/Public holiday charge: Rs.500 extra/show; Extra time: Rs.2,500/hour + GST; Rehearsal: Rs.2,500 for 3 hours + GST.'),
(10, 'Security deposit: Rs.5,000 (refundable as per rules and deductions); Tax: CGST 9% + SGST 9% on applicable charges.');
GO

-- =====================================================================
-- 13. BookingCancellationRules (from terms.html - all 10 cancellation rules)
-- =====================================================================
IF OBJECT_ID('dbo.BookingCancellationRules', 'U') IS NOT NULL DROP TABLE dbo.BookingCancellationRules;
GO

CREATE TABLE dbo.BookingCancellationRules (
    RuleId                  INT IDENTITY(1,1) PRIMARY KEY,
    RuleNumber              INT             NOT NULL,
    RuleDescription         NVARCHAR(MAX)   NOT NULL,
    IsActive                BIT             NOT NULL DEFAULT 1,
    CreatedAt               DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO dbo.BookingCancellationRules (RuleNumber, RuleDescription)
VALUES
(1,  'Cancellation requests must be submitted online through the official website only.'),
(2,  'Cancellation is allowed only for confirmed bookings.'),
(3,  'Refund amount will be calculated based on the date of cancellation as per rules.'),
(4,  'Refund policy: 2 months before event: 90% refund; 1 month before event: 80% refund; 7 days before event: 50% refund; Less than 7 days: No rent refund (security deposit only).'),
(5,  'Refund will be credited to the same bank account/payment mode used for booking.'),
(6,  'Refund processing time may take 7-10 working days.'),
(7,  'Once cancellation is submitted and approved, it cannot be reversed.'),
(8,  'Cancellation request without valid OTP verification will not be accepted.'),
(9,  'The authority reserves the right to approve or reject cancellation in exceptional cases.'),
(10, 'In case of disputes, the decision of the Municipal Commissioner shall be final.');
GO

-- =====================================================================
-- 14. LookupFunctionTypes (from booking.html function name dropdown)
-- =====================================================================
IF OBJECT_ID('dbo.LookupFunctionTypes', 'U') IS NOT NULL DROP TABLE dbo.LookupFunctionTypes;
GO

CREATE TABLE dbo.LookupFunctionTypes (
    FunctionTypeId      INT IDENTITY(1,1) PRIMARY KEY,
    FunctionTypeName    NVARCHAR(50)    NOT NULL UNIQUE,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupFunctionTypes (FunctionTypeName)
VALUES ('Marriage'), ('Birthday'), ('Engagement'), ('Meeting'), ('Other');
GO

-- =====================================================================
-- 15. LookupIdProofTypes (from booking.html ID proof dropdown)
-- =====================================================================
IF OBJECT_ID('dbo.LookupIdProofTypes', 'U') IS NOT NULL DROP TABLE dbo.LookupIdProofTypes;
GO

CREATE TABLE dbo.LookupIdProofTypes (
    IdProofTypeId       INT IDENTITY(1,1) PRIMARY KEY,
    IdProofTypeName     NVARCHAR(50)    NOT NULL UNIQUE,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupIdProofTypes (IdProofTypeName)
VALUES ('Aadhaar'), ('PAN'), ('Driving License'), ('Passport');
GO

-- =====================================================================
-- 16. LookupComplaintCategories (from complaint-registration.html)
-- =====================================================================
IF OBJECT_ID('dbo.LookupComplaintCategories', 'U') IS NOT NULL DROP TABLE dbo.LookupComplaintCategories;
GO

CREATE TABLE dbo.LookupComplaintCategories (
    CategoryId          INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName        NVARCHAR(100)   NOT NULL UNIQUE,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupComplaintCategories (CategoryName)
VALUES ('Booking Related'), ('Facility Issue'), ('Refund & Payment'), ('Cleanliness'), ('Electrical'), ('Other');
GO

-- =====================================================================
-- 17. LookupComplaintSpots (from complaint-registration.html
--     address/exact spot checkboxes)
-- =====================================================================
IF OBJECT_ID('dbo.LookupComplaintSpots', 'U') IS NOT NULL DROP TABLE dbo.LookupComplaintSpots;
GO

CREATE TABLE dbo.LookupComplaintSpots (
    SpotId              INT IDENTITY(1,1) PRIMARY KEY,
    SpotName            NVARCHAR(100)   NOT NULL UNIQUE,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupComplaintSpots (SpotName)
VALUES
('Main Entrance'),
('Near Main Stage'),
('Backstage Area'),
('Dining Hall Corridor'),
('Parking Area'),
('Restroom Side'),
('Power Room Side'),
('Other Spot');
GO

-- =====================================================================
-- 18. LookupHolidayTypes (from add-holidays.html)
-- =====================================================================
IF OBJECT_ID('dbo.LookupHolidayTypes', 'U') IS NOT NULL DROP TABLE dbo.LookupHolidayTypes;
GO

CREATE TABLE dbo.LookupHolidayTypes (
    HolidayTypeId       INT IDENTITY(1,1) PRIMARY KEY,
    HolidayTypeName     NVARCHAR(50)    NOT NULL UNIQUE,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupHolidayTypes (HolidayTypeName)
VALUES ('National'), ('State'), ('Local'), ('Special');
GO

-- =====================================================================
-- 19. LookupPremiseTypes (from add-premises.html / add-premises-rent.html)
-- =====================================================================
IF OBJECT_ID('dbo.LookupPremiseTypes', 'U') IS NOT NULL DROP TABLE dbo.LookupPremiseTypes;
GO

CREATE TABLE dbo.LookupPremiseTypes (
    PremiseTypeId       INT IDENTITY(1,1) PRIMARY KEY,
    PremiseTypeName     NVARCHAR(50)    NOT NULL UNIQUE,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupPremiseTypes (PremiseTypeName)
VALUES ('Hall'), ('Room'), ('Open Space'), ('Gallery');
GO

-- =====================================================================
-- 20. LookupTimeSlots (from booking.html, add-rent.html)
-- =====================================================================
IF OBJECT_ID('dbo.LookupTimeSlots', 'U') IS NOT NULL DROP TABLE dbo.LookupTimeSlots;
GO

CREATE TABLE dbo.LookupTimeSlots (
    TimeSlotId          INT IDENTITY(1,1) PRIMARY KEY,
    TimeSlotName        NVARCHAR(50)    NOT NULL UNIQUE,
    StartTime           TIME            NOT NULL,
    EndTime             TIME            NOT NULL,
    IsEvening           BIT             NOT NULL DEFAULT 0,
    EveningMultiplier   DECIMAL(5,2)    NOT NULL DEFAULT 1.00,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupTimeSlots (TimeSlotName, StartTime, EndTime, IsEvening, EveningMultiplier)
VALUES
('09.00 am - 12.00 pm', '09:00', '12:00', 0, 1.00),
('02.00 pm - 05.00 pm', '14:00', '17:00', 0, 1.00),
('07.00 pm - 10.00 pm', '19:00', '22:00', 1, 1.15);
GO

-- =====================================================================
-- 21. LookupBookingStatuses (from admin-dashboard.html, migration.html)
-- =====================================================================
IF OBJECT_ID('dbo.LookupBookingStatuses', 'U') IS NOT NULL DROP TABLE dbo.LookupBookingStatuses;
GO

CREATE TABLE dbo.LookupBookingStatuses (
    StatusId            INT IDENTITY(1,1) PRIMARY KEY,
    StatusName          NVARCHAR(30)    NOT NULL UNIQUE,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupBookingStatuses (StatusName)
VALUES ('Pending'), ('Accepted'), ('Rejected'), ('Confirmed'), ('Failed');
GO

-- =====================================================================
-- 22. LookupComplaintStatuses (from admin-dashboard.html)
-- =====================================================================
IF OBJECT_ID('dbo.LookupComplaintStatuses', 'U') IS NOT NULL DROP TABLE dbo.LookupComplaintStatuses;
GO

CREATE TABLE dbo.LookupComplaintStatuses (
    StatusId            INT IDENTITY(1,1) PRIMARY KEY,
    StatusName          NVARCHAR(30)    NOT NULL UNIQUE,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupComplaintStatuses (StatusName)
VALUES ('Open'), ('Registered'), ('In Progress'), ('Resolved'), ('Rejected'), ('Closed');
GO

-- =====================================================================
-- 23. LookupHolidayDurations (from add-holidays.html)
-- =====================================================================
IF OBJECT_ID('dbo.LookupHolidayDurations', 'U') IS NOT NULL DROP TABLE dbo.LookupHolidayDurations;
GO

CREATE TABLE dbo.LookupHolidayDurations (
    DurationId          INT IDENTITY(1,1) PRIMARY KEY,
    DurationName        NVARCHAR(50)    NOT NULL UNIQUE,
    IsActive            BIT             NOT NULL DEFAULT 1
);
GO

INSERT INTO dbo.LookupHolidayDurations (DurationName)
VALUES ('Full Day'), ('First Half'), ('Second Half');
GO

-- =====================================================================
-- 24. ExtraChargesConfig (from terms.html - extra time, rehearsal etc.)
-- =====================================================================
IF OBJECT_ID('dbo.ExtraChargesConfig', 'U') IS NOT NULL DROP TABLE dbo.ExtraChargesConfig;
GO

CREATE TABLE dbo.ExtraChargesConfig (
    ChargeId            INT IDENTITY(1,1) PRIMARY KEY,
    ChargeName          NVARCHAR(100)   NOT NULL,
    ChargeAmount        DECIMAL(12,2)   NOT NULL,
    ChargeUnit          NVARCHAR(50)    NOT NULL,          -- per hour, per 3 hours, per show, per day
    GSTApplicable       BIT             NOT NULL DEFAULT 1,
    Description         NVARCHAR(500)   NULL,
    IsActive            BIT             NOT NULL DEFAULT 1,
    CreatedAt           DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO dbo.ExtraChargesConfig (ChargeName, ChargeAmount, ChargeUnit, GSTApplicable, Description)
VALUES
('Weekend/Public Holiday Extra',    500.00,  'per show',      1, 'Rs.500 extra per show on weekends and public holidays'),
('Extra Time Charge',              2500.00,  'per hour',      1, 'Rs.2,500 per hour + GST for extra time beyond allotted slot'),
('Rehearsal Charge',               2500.00,  'per 3 hours',   1, 'Rs.2,500 for 3 hours + GST for rehearsal'),
('Evening Slot Variant B',          500.00,  'per day',       1, 'Rs.500 additional per day for evening slot Variant B'),
('Security Deposit',               5000.00,  'per booking',   0, 'Rs.5,000 refundable security deposit per booking');
GO

-- =====================================================================
-- 25. SMCPaymentBankDetails (from booking.html payment panel -
--     static bank info for receiving payments)
-- =====================================================================
IF OBJECT_ID('dbo.SMCPaymentBankDetails', 'U') IS NOT NULL DROP TABLE dbo.SMCPaymentBankDetails;
GO

CREATE TABLE dbo.SMCPaymentBankDetails (
    BankDetailId        INT IDENTITY(1,1) PRIMARY KEY,
    BankName            NVARCHAR(200)   NOT NULL,
    AccountName         NVARCHAR(200)   NOT NULL,
    AccountNo           NVARCHAR(20)    NOT NULL,
    IFSC                NVARCHAR(11)    NOT NULL,
    BranchName          NVARCHAR(200)   NOT NULL,
    IsActive            BIT             NOT NULL DEFAULT 1,
    CreatedAt           DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO dbo.SMCPaymentBankDetails (BankName, AccountName, AccountNo, IFSC, BranchName)
VALUES
('State Bank of India', 'Solapur Municipal Corporation', '123456789012', 'SBIN0000456', 'Solapur Main');
GO

-- =====================================================================
-- 26. BookingWindowConfig (from topbar across all pages)
-- =====================================================================
IF OBJECT_ID('dbo.BookingWindowConfig', 'U') IS NOT NULL DROP TABLE dbo.BookingWindowConfig;
GO

CREATE TABLE dbo.BookingWindowConfig (
    ConfigId            INT IDENTITY(1,1) PRIMARY KEY,
    WindowStartDate     DATE            NOT NULL,
    WindowEndDate       DATE            NOT NULL,
    MaxAdvanceDays      INT             NOT NULL DEFAULT 90,
    IsActive            BIT             NOT NULL DEFAULT 1,
    CreatedAt           DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO dbo.BookingWindowConfig (WindowStartDate, WindowEndDate, MaxAdvanceDays)
VALUES ('2026-02-14', '2026-05-15', 90);
GO

-- =====================================================================
-- 27. GalleryMedia (from gallery.html - photos and videos)
-- =====================================================================
IF OBJECT_ID('dbo.GalleryMedia', 'U') IS NOT NULL DROP TABLE dbo.GalleryMedia;
GO

CREATE TABLE dbo.GalleryMedia (
    MediaId             INT IDENTITY(1,1) PRIMARY KEY,
    MediaType           NVARCHAR(10)    NOT NULL,              -- Photo, Video
    Title               NVARCHAR(200)   NOT NULL,
    FilePath            NVARCHAR(500)   NOT NULL,              -- image path or video embed URL
    AltText             NVARCHAR(300)   NULL,
    SortOrder           INT             NOT NULL DEFAULT 0,
    IsActive            BIT             NOT NULL DEFAULT 1,
    CreatedAt           DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO dbo.GalleryMedia (MediaType, Title, FilePath, AltText, SortOrder)
VALUES
('Photo', 'Mandir Entrance',       'assets/1.jpg', 'Hutatma Smruti Mandir front view', 1),
('Photo', 'Facility Overview',     'assets/2.jpg', 'Facility overview', 2),
('Photo', 'Venue Surroundings',    'assets/3.jpg', 'Venue and surroundings', 3),
('Photo', 'Hall & Entrance',       'assets/1.jpg', 'Hall and entrance', 4),
('Photo', 'Civic Event Venue',     'assets/2.jpg', 'Civic event venue', 5),
('Photo', 'Mandir Complex',        'assets/3.jpg', 'Mandir complex', 6),
('Video', 'Hutatma Smruti Mandir Overview', 'https://www.youtube.com/embed/dQw4w9WgXcQ', 'Overview video of Hutatma Smruti Mandir', 1),
('Video', 'Booking Process Guide',          'https://www.youtube.com/embed/dQw4w9WgXcQ', 'How to book premises online', 2);
GO

-- =====================================================================
-- 28. ContactInfo (from contact.html)
-- =====================================================================
IF OBJECT_ID('dbo.ContactInfo', 'U') IS NOT NULL DROP TABLE dbo.ContactInfo;
GO

CREATE TABLE dbo.ContactInfo (
    ContactId           INT IDENTITY(1,1) PRIMARY KEY,
    ContactType         NVARCHAR(50)    NOT NULL,              -- Address, Phone, Email, Map
    ContactLabel        NVARCHAR(200)   NOT NULL,
    ContactValue        NVARCHAR(500)   NOT NULL,
    ExternalLink        NVARCHAR(500)   NULL,
    IsActive            BIT             NOT NULL DEFAULT 1,
    CreatedAt           DATETIME2       NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO dbo.ContactInfo (ContactType, ContactLabel, ContactValue, ExternalLink)
VALUES
('Address', 'Office Address', 'Indrabhuvan, Ambedkar Chowk, Solapur-413001, Maharashtra, India.', NULL),
('Phone',   'Department Contact No', 'Department Contact Numbers PDF', 'http://www.solapurcorporation.gov.in/contact_us/%E0%A4%96%E0%A4%BE%E0%A4%A4%E0%A5%8D%E0%A4%AF%E0%A4%BE%E0%A4%82%E0%A4%9A%E0%A5%87%20%E0%A4%B8%E0%A4%82%E0%A4%AA%E0%A4%B0%E0%A5%8D%E0%A4%95%20%E0%A4%A8%E0%A4%82%E0%A4%AC%E0%A4%B0.pdf'),
('Email',   'Department Chairperson No', 'Department Chairperson Email/ID PDF', 'http://www.solapurcorporation.gov.in/contact_us/%E0%A4%96%E0%A4%BE%E0%A4%A4%E0%A5%87%E0%A4%AA%E0%A5%8D%E0%A4%B0%E0%A4%AE%E0%A5%81%E0%A4%96%E0%A4%BE%E0%A4%82%E0%A4%9A%E0%A5%87%20%E0%A4%88-%E0%A4%AE%E0%A5%87%E0%A4%B2%20%E0%A4%86%E0%A4%AF%20%E0%A4%A1%E0%A5%80.pdf'),
('Map',     'Google Maps Location', 'Hutatma Smruti Mandir, Solapur', 'https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3801.5836363957687!2d75.89804871136354!3d17.669868383196466!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3bc5da78bc7dd5f1%3A0xf175aa31edaeaedd!2sHutatma%20Smruti%20Mandir!5e0!3m2!1sen!2sin');
GO

-- =====================================================================
-- END OF SCRIPT
-- Total Tables: 28
-- All data from HTML files has been captured without missing any field.
-- Premises & Rent tables are COMBINED into PremisesAndRent as requested.
-- =====================================================================

PRINT '=== Hutatma Smruti Mandir Database Created Successfully ===';
PRINT 'Total Tables: 28';
PRINT 'Combined Table: PremisesAndRent (Premises + Rent merged)';
PRINT 'All lookup/master data inserted.';
GO
