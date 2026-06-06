IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'MediFlowCoreDb')
BEGIN
    CREATE DATABASE MediFlowCoreDb;
END
GO

USE MediFlowCoreDb;
GO

-- SCHEMAS
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'clinic') EXEC('CREATE SCHEMA clinic');
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'billing') EXEC('CREATE SCHEMA billing');
GO

-- TABLAS: clinic
CREATE TABLE clinic.Specialties (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(500),
    -- Audit fields
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    CreatedBy NVARCHAR(100) NOT NULL DEFAULT 'System',
    UpdatedBy NVARCHAR(100),
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE clinic.Doctors (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    SpecialtyId UNIQUEIDENTIFIER NOT NULL,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    LicenseNumber NVARCHAR(50) NOT NULL UNIQUE,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    CreatedBy NVARCHAR(100) NOT NULL DEFAULT 'System',
    UpdatedBy NVARCHAR(100),
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Doctors_Specialties FOREIGN KEY (SpecialtyId) REFERENCES clinic.Specialties(Id)
);

CREATE TABLE clinic.Patients (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    DateOfBirth DATE NOT NULL,
    DocumentNumber NVARCHAR(50) NOT NULL UNIQUE,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    CreatedBy NVARCHAR(100) NOT NULL DEFAULT 'System',
    UpdatedBy NVARCHAR(100),
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE clinic.Appointments (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    PatientId UNIQUEIDENTIFIER NOT NULL,
    DoctorId UNIQUEIDENTIFIER NOT NULL,
    AppointmentDate DATETIME2 NOT NULL,
    Status NVARCHAR(50) NOT NULL CHECK (Status IN ('Scheduled', 'Completed', 'Cancelled')),
    Notes NVARCHAR(MAX),
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    CreatedBy NVARCHAR(100) NOT NULL DEFAULT 'System',
    UpdatedBy NVARCHAR(100),
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Appointments_Patients FOREIGN KEY (PatientId) REFERENCES clinic.Patients(Id),
    CONSTRAINT FK_Appointments_Doctors FOREIGN KEY (DoctorId) REFERENCES clinic.Doctors(Id)
);

-- TABLAS: billing
CREATE TABLE billing.Invoices (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    AppointmentId UNIQUEIDENTIFIER NOT NULL,
    Amount DECIMAL(18,2) NOT NULL,
    IssueDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    Status NVARCHAR(50) NOT NULL CHECK (Status IN ('Pending', 'Paid', 'Cancelled')),
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    CreatedBy NVARCHAR(100) NOT NULL DEFAULT 'System',
    UpdatedBy NVARCHAR(100),
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Invoices_Appointments FOREIGN KEY (AppointmentId) REFERENCES clinic.Appointments(Id)
);

-- INDICES
CREATE NONCLUSTERED INDEX IX_Appointments_Date ON clinic.Appointments(AppointmentDate);
CREATE NONCLUSTERED INDEX IX_Patients_DocNum ON clinic.Patients(DocumentNumber);
GO

-- SEEDS INITIALS
DECLARE @CardioId UNIQUEIDENTIFIER = NEWID();
INSERT INTO clinic.Specialties (Id, Name, Description) VALUES (@CardioId, 'Cardiology', 'Heart and blood vessels');

DECLARE @DoctorId UNIQUEIDENTIFIER = NEWID();
INSERT INTO clinic.Doctors (Id, SpecialtyId, FirstName, LastName, LicenseNumber) 
VALUES (@DoctorId, @CardioId, 'John', 'Doe', 'MED-12345');

DECLARE @PatientId UNIQUEIDENTIFIER = NEWID();
INSERT INTO clinic.Patients (Id, FirstName, LastName, DateOfBirth, DocumentNumber) 
VALUES (@PatientId, 'Jane', 'Smith', '1985-05-15', 'ID-987654');
GO

-- VIEWS
CREATE OR ALTER VIEW clinic.vw_DoctorAppointments AS
SELECT 
    a.Id as AppointmentId,
    d.FirstName + ' ' + d.LastName as DoctorName,
    p.FirstName + ' ' + p.LastName as PatientName,
    a.AppointmentDate,
    a.Status
FROM clinic.Appointments a
JOIN clinic.Doctors d ON a.DoctorId = d.Id
JOIN clinic.Patients p ON a.PatientId = p.Id
WHERE a.IsDeleted = 0 AND d.IsDeleted = 0 AND p.IsDeleted = 0;
GO

CREATE OR ALTER VIEW billing.vw_MonthlyRevenue AS
SELECT 
    YEAR(IssueDate) as [Year],
    MONTH(IssueDate) as [Month],
    SUM(Amount) as TotalRevenue
FROM billing.Invoices
WHERE Status = 'Paid' AND IsDeleted = 0
GROUP BY YEAR(IssueDate), MONTH(IssueDate);
GO

-- STORED PROCEDURES
CREATE OR ALTER PROCEDURE clinic.sp_GetDoctorAvailability
    @DoctorId UNIQUEIDENTIFIER,
    @Date DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT AppointmentDate, Status 
    FROM clinic.Appointments 
    WHERE DoctorId = @DoctorId 
    AND CAST(AppointmentDate AS DATE) = @Date
    AND IsDeleted = 0;
END;
GO