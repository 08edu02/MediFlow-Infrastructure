CREATE SCHEMA IF NOT EXISTS analytics;

CREATE TABLE analytics.DailyAppointmentsReport (
    Id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ReportDate DATE NOT NULL,
    TotalAppointments INT NOT NULL,
    CompletedAppointments INT NOT NULL,
    CancelledAppointments INT NOT NULL,
    SpecialtyBreakdown JSONB,
    GeneratedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE analytics.MonthlyRevenueReport (
    Id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ReportYear INT NOT NULL,
    ReportMonth INT NOT NULL,
    TotalRevenue DECIMAL(18,2) NOT NULL,
    PendingRevenue DECIMAL(18,2) NOT NULL,
    GeneratedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes para Reporting
CREATE INDEX IX_DailyAppts_Date ON analytics.DailyAppointmentsReport(ReportDate DESC);
CREATE INDEX IX_MonthlyRev_Date ON analytics.MonthlyRevenueReport(ReportYear, ReportMonth);

-- Seed Data
INSERT INTO analytics.MonthlyRevenueReport (ReportYear, ReportMonth, TotalRevenue, PendingRevenue)
VALUES (2024, 1, 150000.00, 15000.00);

-- Vista Analítica Compleja
CREATE VIEW analytics.vw_RevenueGrowth AS
SELECT 
    ReportYear, 
    ReportMonth, 
    TotalRevenue,
    LAG(TotalRevenue) OVER (ORDER BY ReportYear, ReportMonth) as PreviousMonthRevenue,
    (TotalRevenue - LAG(TotalRevenue) OVER (ORDER BY ReportYear, ReportMonth)) / NULLIF(LAG(TotalRevenue) OVER (ORDER BY ReportYear, ReportMonth), 0) * 100 as GrowthPercentage
FROM analytics.MonthlyRevenueReport;