
-- =====================================================
-- ELSEWEDY SCHOOL SYSTEM DATABASE - MERGED SCRIPT
-- This script combines both versions with all improvements
-- =====================================================

-- =====================================================
-- 0. DROPPING AND RECREATING THE DATABASE (FOR CLEAN SLATE)
-- This ensures a completely fresh start, resolving persistent "object already exists" errors.
-- =====================================================

PRINT 'Checking for and dropping existing database...';

-- Switch to master to ensure the target database is not in use by the current session.
USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'ElsewedySchoolSys')
BEGIN
    ALTER DATABASE [ElsewedySchoolSys] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [ElsewedySchoolSys];
    PRINT 'Existing database [ElsewedySchoolSys] dropped successfully.';
END
ELSE
BEGIN
    PRINT 'Database [ElsewedySchoolSys] does not exist, proceeding with creation.';
END
;

PRINT 'Creating new database [ElsewedySchoolSys]...';
CREATE DATABASE [ElsewedySchoolSys];
;

ALTER DATABASE [ElsewedySchoolSys] COLLATE Arabic_100_CI_AI;
;
USE [ElsewedySchoolSys]
GO

-- =====================================================
-- 1. ROBUSTLY DROP EXISTING OBJECTS (redundant after database drop, but kept for robustness if database drop is skipped)
-- This section ensures all related objects are dropped in the correct order
-- to prevent "referenced by FOREIGN KEY" and "already an object" errors.
-- =====================================================

PRINT 'Dropping existing foreign key constraints, triggers, and tables (if any residual objects exist)...';

-- **ENHANCED ROBUSTNESS**: Drop all foreign key constraints across the entire database.
DECLARE @drop_fk_sql NVARCHAR(MAX) = N'';
SELECT @drop_fk_sql += N'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(fk.parent_object_id)) + '.' + QUOTENAME(OBJECT_NAME(fk.parent_object_id)) +
    ' DROP CONSTRAINT ' + QUOTENAME(fk.name) + ';'
FROM sys.foreign_keys AS fk;

EXEC sp_executesql @drop_fk_sql;
;

-- Drop existing triggers (if any were previously created).
-- Triggers are not part of the current schema design, so these are commented out.
IF OBJECT_ID('tr_Grade_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Grade_updated_at;
IF OBJECT_ID('tr_Class_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Class_updated_at;
IF OBJECT_ID('tr_Team_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Team_updated_at;
IF OBJECT_ID('tr_Account_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Account_updated_at;
IF OBJECT_ID('tr_Task_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Task_updated_at;
IF OBJECT_ID('tr_StudentTask_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_StudentTask_updated_at;
IF OBJECT_ID('tr_Report_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Report_updated_at;
IF OBJECT_ID('tr_Status_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Status_updated_at;
IF OBJECT_ID('tr_AccountType_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_AccountType_updated_at;
IF OBJECT_ID('tr_StudentExtension_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_StudentExtension_updated_at;
IF OBJECT_ID('tr_ReviewerSupervisorExtension_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_ReviewerSupervisorExtension_updated_at;
IF OBJECT_ID('tr_CapstoneSupervisorExtension_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_CapstoneSupervisorExtension_updated_at;
IF OBJECT_ID('tr_SuperAdminExtension_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_SuperAdminExtension_updated_at;
IF OBJECT_ID('tr_Session_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Session_updated_at;
IF OBJECT_ID('tr_TicketType_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_TicketType_updated_at;
IF OBJECT_ID('tr_SubordinateTicket_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_SubordinateTicket_updated_at;
IF OBJECT_ID('tr_Project_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Project_updated_at;
IF OBJECT_ID('tr_TeamMember_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_TeamMember_updated_at;
IF OBJECT_ID('tr_Scholarship_updated_at', 'TR') IS NOT NULL DROP TRIGGER tr_Scholarship_updated_at;
;

-- Drop tables in reverse order of (conceptual) dependency to ensure smooth removal.
IF OBJECT_ID('dbo.AdmissionProfile', 'U') IS NOT NULL DROP TABLE dbo.AdmissionProfile;
IF OBJECT_ID('dbo.StudentExtension', 'U') IS NOT NULL DROP TABLE dbo.StudentExtension;
IF OBJECT_ID('dbo.ReviewerSupervisorExtension', 'U') IS NOT NULL DROP TABLE dbo.ReviewerSupervisorExtension;
IF OBJECT_ID('dbo.CapstoneSupervisorExtension', 'U') IS NOT NULL DROP TABLE dbo.CapstoneSupervisorExtension;
IF OBJECT_ID('dbo.SuperAdminExtension', 'U') IS NOT NULL DROP TABLE dbo.SuperAdminExtension;
IF OBJECT_ID('dbo.StudentTask', 'U') IS NOT NULL DROP TABLE dbo.StudentTask;
IF OBJECT_ID('dbo.Report', 'U') IS NOT NULL DROP TABLE dbo.Report;
IF OBJECT_ID('dbo.Task', 'U') IS NOT NULL DROP TABLE dbo.Task;
IF OBJECT_ID('dbo.TeamMember', 'U') IS NOT NULL DROP TABLE dbo.TeamMember;
IF OBJECT_ID('dbo.Team', 'U') IS NOT NULL DROP TABLE dbo.Team;
IF OBJECT_ID('dbo.Project', 'U') IS NOT NULL DROP TABLE dbo.Project;
IF OBJECT_ID('dbo.Scholarship', 'U') IS NOT NULL DROP TABLE dbo.Scholarship;
IF OBJECT_ID('dbo.SubordinateTicket', 'U') IS NOT NULL DROP TABLE dbo.SubordinateTicket;
IF OBJECT_ID('dbo.Grade', 'U') IS NOT NULL DROP TABLE dbo.Grade;
IF OBJECT_ID('dbo.Class', 'U') IS NOT NULL DROP TABLE dbo.Class;
IF OBJECT_ID('dbo.Session', 'U') IS NOT NULL DROP TABLE dbo.Session;
IF OBJECT_ID('dbo.TicketType', 'U') IS NOT NULL DROP TABLE dbo.TicketType;
IF OBJECT_ID('dbo.Login', 'U') IS NOT NULL DROP TABLE dbo.Login;
IF OBJECT_ID('dbo.Achievements', 'U') IS NOT NULL DROP TABLE dbo.Achievements;
IF OBJECT_ID('dbo.EmploymentRequests', 'U') IS NOT NULL DROP TABLE dbo.EmploymentRequests;
IF OBJECT_ID('dbo.Notifications', 'U') IS NOT NULL DROP TABLE dbo.Notifications;
IF OBJECT_ID('dbo.Account', 'U') IS NOT NULL DROP TABLE dbo.Account;
-- Dropping the old AccountType table and the new Roles table
IF OBJECT_ID('dbo.AccountType', 'U') IS NOT NULL DROP TABLE dbo.AccountType;
IF OBJECT_ID('dbo.Roles', 'U') IS NOT NULL DROP TABLE dbo.Roles;
IF OBJECT_ID('dbo.Status', 'U') IS NOT NULL DROP TABLE dbo.Status;
IF OBJECT_ID('dbo.EmailSettings', 'U') IS NOT NULL DROP TABLE dbo.EmailSettings;
;

PRINT 'Existing objects dropped successfully (if any were present).';

-- =====================================================
-- 2. CREATE TABLES
-- All primary keys are BIGINT.
-- No 'created_at' and 'updated_at' fields.
-- Naming convention: PascalCase for tables and columns.
-- =====================================================

PRINT 'Creating new tables...';

-- dbo.Status: Lookup table for various statuses across the system.
CREATE TABLE dbo.Status (
    -- Primary key: Unique identifier for a status. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Name of the status (e.g., 'Active', 'Completed', 'Pending'). Converted to NVARCHAR(MAX).
    StatusName NVARCHAR(MAX) NOT NULL,
    -- Optional: Specifies which entity/table this status typically applies to (e.g., 'Account', 'Task'). Converted to NVARCHAR(MAX).
    BusinessEntity NVARCHAR(MAX) NULL,
    -- New column: Order number for sorting statuses.
    OrderNo INT NULL,

    CONSTRAINT PK_Status PRIMARY KEY (Id)
);
;

-- dbo.Roles (formerly AccountType): Lookup table for different types of user accounts.
CREATE TABLE dbo.Roles (
    -- Primary key: Unique identifier for a role. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Name of the role (e.g., 'Admin', 'Teacher', 'Student').
    -- **FIXED**: Changed from NVARCHAR(MAX) to NVARCHAR(50) to allow UNIQUE constraint.
    RoleName NVARCHAR(50) NOT NULL UNIQUE,
    -- New column: Order number for sorting roles.
    OrderNo INT NULL,
    -- New column: Business entity associated with the role.
    BusinessEntity NVARCHAR(MAX) NULL,

    CONSTRAINT PK_Roles PRIMARY KEY (Id)
);
;

-- dbo.Account: Central table for all users.
CREATE TABLE dbo.Account (
    -- Primary key: Unique identifier for an account. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- User's National ID, must be unique. 
    -- **FIXED**: Changed from NVARCHAR(MAX) to NVARCHAR(50) to allow UNIQUE constraint.
    NationalId NVARCHAR(50) NOT NULL UNIQUE,
    -- User's password hash (should be hashed in application). Converted to NVARCHAR(MAX).
    PasswordHash NVARCHAR(MAX) NOT NULL,
    -- User's email address, must be unique. 
    -- **FIXED**: Changed from NVARCHAR(MAX) to NVARCHAR(100) to allow UNIQUE constraint.
    Email NVARCHAR(100) NOT NULL UNIQUE,
    -- User's phone. Converted to NVARCHAR(MAX).
    Phone NVARCHAR(MAX) NULL,
    -- Reference to the account role ID from `Roles`. Changed to BIGINT.
    RoleId BIGINT NOT NULL,
    -- Full name of the account holder (English). Converted to NVARCHAR(MAX).
    FullNameEN NVARCHAR(MAX) NOT NULL,
    -- Full name of the account holder (Arabic). Converted to NVARCHAR(MAX).
    FullNameAR NVARCHAR(MAX) NOT NULL,
    -- Token for password reset. Converted to NVARCHAR(MAX).
    ResetToken NVARCHAR(MAX) NULL,
    -- Expiry date/time for the reset token.
    ResetTokenExpiry DATETIME2 NULL,
    -- Created at this is time of creation of Account
    Created_at DATE DEFAULT GETDATE(),
    -- Flag indicating if the account is active (0=Inactive, 1=Active).
    IsActive BIT NOT NULL DEFAULT 1,
    -- Status of the account (e.g., 'Active'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_Account PRIMARY KEY (Id)
);
;

-- dbo.Login: Stores login credentials.
CREATE TABLE dbo.Login (
    -- Primary key: Unique identifier for the login record. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Foreign key: Refers to the related account in the `Account` table. Changed from INT to BIGINT.
    AccountId BIGINT NOT NULL,
    -- Email associated with the login. Converted to NVARCHAR(MAX).
    Email NVARCHAR(MAX) NOT NULL,
    -- Hashed password for the login. Converted to NVARCHAR(MAX).
    PasswordHash NVARCHAR(MAX) NOT NULL,
    -- Status of the login record. Changed from INT to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_Login PRIMARY KEY (Id)
);
;

-- Achievements Table
CREATE TABLE dbo.Achievements (
    -- Primary key: Unique identifier for an achievement. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Title of the achievement. Converted to NVARCHAR(MAX).
    Title NVARCHAR(MAX),
    -- Detailed description of the achievement. Converted to NVARCHAR(MAX).
    Description NVARCHAR(MAX) NOT NULL,
    -- URL of an image associated with the achievement. Converted to NVARCHAR(MAX).
    ImageUrl NVARCHAR(MAX) NOT NULL,

    CONSTRAINT PK_Achievements PRIMARY KEY (Id)
);
;

-- EmploymentRequests Table
CREATE TABLE dbo.EmploymentRequests (
    -- Primary key: Unique identifier for an employment request. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Name of the company submitting the request. Converted to NVARCHAR(MAX).
    CompanyName NVARCHAR(MAX) NOT NULL,
    -- LinkedIn profile URL of the company. Converted to NVARCHAR(MAX).
    LinkedInUrl NVARCHAR(MAX) NOT NULL,
    -- Email address of the company. Converted to NVARCHAR(MAX).
    CompanyEmail NVARCHAR(MAX) NOT NULL,
    -- Phone number of the company. Converted to NVARCHAR(MAX).
    CompanyPhone NVARCHAR(MAX) NOT NULL,
    -- Physical address of the company. Converted to NVARCHAR(MAX).
    Address NVARCHAR(MAX) NOT NULL,
    -- Specialization or field of employment requested. Converted to NVARCHAR(MAX).
    Specialization NVARCHAR(MAX) NOT NULL,
    -- Amount or salary range for the employment. Converted to NVARCHAR(MAX).
    Amount NVARCHAR(MAX) NOT NULL,
    -- Name of the individual owning/submitting the request. Converted to NVARCHAR(MAX).
    OwnerName NVARCHAR(MAX) NOT NULL,
    -- Phone number of the individual owning/submitting the request. Converted to NVARCHAR(MAX).
    OwnerPhone NVARCHAR(MAX) NOT NULL,
    -- Email address of the individual owning/submitting the request. Converted to NVARCHAR(MAX).
    OwnerEmail NVARCHAR(MAX) NOT NULL,
    -- Type of employment (e.g., 'Full-time', 'Part-time', 'Internship'). Converted to NVARCHAR(MAX).
    EmploymentType NVARCHAR(MAX) NOT NULL,
    -- Status of the employment request (e.g., 'Pending', 'Approved', 'Rejected'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,
    -- Date and time when the request was submitted.
    RequestDate DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT PK_EmploymentRequests PRIMARY KEY (Id)
);
;

-- dbo.Grade: Represents academic grades or levels in the educational system.
CREATE TABLE dbo.Grade (
    -- Primary key: Unique identifier for a grade. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Name of the grade (e.g., "Grade 10", "Senior Year"). Converted to NVARCHAR(MAX).
    GradeName NVARCHAR(MAX) NOT NULL,
    -- Optional: Reference to a parent grade, allowing for hierarchical structures. Changed to BIGINT.
    ParentGradeId BIGINT NULL,
    -- Reference to the account ID of an admin who manages this grade. Changed to BIGINT.
    AdminAccountId BIGINT NULL,
    -- Status of the grade (e.g., 'Active'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_Grade PRIMARY KEY (Id)
);
;

-- dbo.Class: Represents individual classes taught within specific grades.
CREATE TABLE dbo.Class (
    -- Primary key: Unique identifier for a class. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Name of the class (e.g., "101A", "Math Advanced"). Converted to NVARCHAR(MAX).
    ClassName NVARCHAR(MAX) NOT NULL,
    -- Reference to the grade ID this class belongs to. Changed to BIGINT.
    GradeId BIGINT NOT NULL,
    -- Status of the class (e.g., 'Active'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_Class PRIMARY KEY (Id)
);
;

-- dbo.Session: Represents academic sessions or periods.
CREATE TABLE dbo.Session (
    -- Primary key: Unique identifier for a session. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Session number or identifier.
    SessionNo INT NULL,
    -- Start Date of the session.
    FromDate DATE NULL,
    -- End Date of the session.
    ToDate DATE NULL,
    -- Status of the session (e.g., 'Active', 'Completed'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,
    -- Optional notes about the session. Converted to NVARCHAR(MAX).
    Note NVARCHAR(MAX) NULL,

    CONSTRAINT PK_Session PRIMARY KEY (Id)
);
;

-- dbo.TicketType: Lookup table for different types of tickets (e.g., Late, Absence).
CREATE TABLE dbo.TicketType (
    -- Primary key: Unique identifier for a ticket type. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Name of the ticket type (e.g., 'Late', 'Eating', 'Absence'). Converted to NVARCHAR(MAX).
    TicketTypeName NVARCHAR(MAX) NOT NULL,
    -- Order number for sorting ticket types.
    OrderNo INT NULL,
    -- Business entity associated with the ticket type. Converted to NVARCHAR(MAX).
    BusinessEntity NVARCHAR(MAX) NULL,
    -- Status of the ticket type (e.g., 'Active'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_TicketType PRIMARY KEY (Id)
);
;

-- dbo.EmailSettings: Stores configuration for email sending.
CREATE TABLE dbo.EmailSettings (
    -- Primary key added as a requirement.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- SMTP server address. Converted to NVARCHAR(MAX).
    SmtpServer NVARCHAR(MAX) NULL,
    -- SMTP port number.
    SmtpPort INT NULL,
    -- SMTP username for authentication. Converted to NVARCHAR(MAX).
    SmtpUsername NVARCHAR(MAX) NULL,
    -- SMTP password for authentication. Converted to NVARCHAR(MAX).
    SmtpPassword NVARCHAR(MAX) NULL,
    -- Sender email address. Converted to NVARCHAR(MAX).
    SenderEmail NVARCHAR(MAX) NULL,

    CONSTRAINT PK_EmailSettings PRIMARY KEY (Id)
);
;

-- dbo.Project: Represents academic projects.
CREATE TABLE dbo.Project (
    -- Primary key: Unique identifier for a project. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Project name in Arabic. Converted to NVARCHAR(MAX).
    NameAR NVARCHAR(MAX) NULL,
    -- Project name in English. Converted to NVARCHAR(MAX).
    NameEN NVARCHAR(MAX) NOT NULL,
    -- Name of Company Name. Converted to NVARCHAR(MAX).
    CompanyName NVARCHAR(MAX) NOT NULL DEFAULT 'ELSEWEDY',
    -- Additional Information for project Request. Converted to NVARCHAR(MAX).
    AdditionalInformation NVARCHAR(MAX) NULL,
    -- Date of project creation.
    DateOfCreation DATETIME2 NOT NULL DEFAULT GETDATE(),
    -- Detailed description of the project. Converted to NVARCHAR(MAX).
    ProjectDescription NVARCHAR(MAX) NOT NULL,
    -- Status of the project (e.g., 'Pending', 'In Progress', 'Completed'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,
    -- Foreign Key to Account Table: Supervisor account ID for this project. Changed to BIGINT.
    SupervisorAccountId BIGINT NOT NULL,

    CONSTRAINT PK_Project PRIMARY KEY (Id)
);
;

-- dbo.Team: Represents student teams.
CREATE TABLE dbo.Team (
    -- Primary key: Unique identifier for a team. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Name of the team. Converted to NVARCHAR(MAX).
    TeamName NVARCHAR(MAX) NOT NULL,
    -- Reference to the account ID of the student who is the team leader. Changed to BIGINT.
    TeamLeaderAccountId BIGINT NULL,
    -- Reference to the class ID this team belongs to. Changed to BIGINT.
    ClassId BIGINT NOT NULL,
    -- Reference to the account ID of the supervisor for this team. Changed to BIGINT.
    SupervisorAccountId BIGINT NULL,
    -- Reference to the project ID associated with this team. Changed to BIGINT.
    ProjectId BIGINT NULL,
    -- Status of the team (e.g., 'Active'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_Team PRIMARY KEY (Id)
);
;

-- dbo.TeamMember: Links individual accounts to teams.
CREATE TABLE dbo.TeamMember (
    -- Primary key: Unique identifier for this team member record. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Reference to the team ID. Changed to BIGINT.
    TeamId BIGINT NOT NULL,
    -- Reference to the account ID of the team member. Changed to BIGINT.
    TeamMemberAccountId BIGINT NOT NULL,
    -- Description or role of the team member within the team. Converted to NVARCHAR(MAX).
    TeamMemberDescription NVARCHAR(MAX) NULL,
    -- Status of the team member record (e.g., 'Active'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_TeamMember PRIMARY KEY (Id)
);
;

-- dbo.Scholarship: Represents scholarships offered to students.
CREATE TABLE dbo.Scholarship (
    -- Primary key: Unique identifier for a scholarship. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Name of the scholarship. Converted to NVARCHAR(MAX).
    ScholarshipName NVARCHAR(MAX) NOT NULL,
    -- Amount of the scholarship.
    Amount MONEY NOT NULL,
    -- Provider of the scholarship. Converted to NVARCHAR(MAX).
    ProviderName NVARCHAR(MAX) NOT NULL,
    -- Start date of the scholarship.
    StartDate DATE NULL,
    -- End date of the scholarship.
    EndDate DATE NULL,
    -- Status of the scholarship (e.g., 'Active', 'Closed'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_Scholarship PRIMARY KEY (Id)
);
;

-- dbo.Task: Represents individual assignments or tasks.
CREATE TABLE dbo.Task (
    -- Primary key: Unique identifier for a task. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Name of the task. Converted to NVARCHAR(MAX).
    TaskName NVARCHAR(MAX) NOT NULL,
    -- Detailed instructions or description for the task. Converted to NVARCHAR(MAX).
    TaskDescription NVARCHAR(MAX) NULL,
    -- Reference to the account ID of the assigned user. Changed from INT to BIGINT.
    AssignedToID BIGINT NULL,
    -- Reference to the account ID of the user who assigned the task. Changed from INT to BIGINT.
    AssignedByID BIGINT NULL,
    -- Due date for the task (Added from second script).
    DueDate DATE NULL,
    -- Date and time of task creation.
    CreatedAt DATE DEFAULT GETDATE(),
    -- Deadline for the task.
    TaskDeadline DATETIME NOT NULL,
    -- Optional: Link to a GitHub repository related to the task. Converted to NVARCHAR(MAX).
    GithubLink NVARCHAR(MAX) NULL,
    -- Reference to the grade ID this task is associated with. Changed to BIGINT.
    GradeId BIGINT NULL,
    -- Reference to the account ID of the admin who created/manages this task. Changed to BIGINT.
    AdminAccountId BIGINT NULL,
    -- Status of the task (e.g., 'Active', 'Pending'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_Task PRIMARY KEY (Id)
);
;

-- dbo.StudentTask: Links students to tasks and tracks their completion status.
CREATE TABLE dbo.StudentTask (
    -- Primary key: Unique identifier for this student-task record. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Reference to the student's account ID. Changed to BIGINT.
    StudentAccountId BIGINT NOT NULL,
    -- Reference to the task ID. Changed to BIGINT.
    TaskId BIGINT NOT NULL,
    -- Flag indicating if the student has completed the task (0=No, 1=Yes).
    IsCompleted BIT NOT NULL DEFAULT 0,
    -- Timestamp when the task was marked as completed (nullable if not completed).
    CompletedAt DATETIME NULL,
    -- Status of the student's task (e.g., 'Pending', 'Completed'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_StudentTask PRIMARY KEY (Id)
);
;

-- dbo.Report: Stores user-submitted reports or feedback.
CREATE TABLE dbo.Report (
    -- Primary key: Unique identifier for a report. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Title or subject of the report. Converted to NVARCHAR(MAX).
    Title NVARCHAR(MAX) NOT NULL,
    -- Timestamp when the report was submitted.
    SubmissionDate DATETIME NOT NULL DEFAULT GETDATE(),
    -- Main message or body of the report. Converted to NVARCHAR(MAX).
    ReportMessage NVARCHAR(MAX) NOT NULL,
    -- Reference to the account ID of the user who submitted the report. Changed to BIGINT.
    SubmitterAccountId BIGINT NOT NULL,
    -- Status of the report (e.g., 'Pending', 'Approved', 'Rejected'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_Report PRIMARY KEY (Id)
);
;

-- dbo.SubordinateTicket: Represents tickets raised by subordinates or for specific entities.
CREATE TABLE dbo.SubordinateTicket (
    -- Primary key: Unique identifier for a subordinate ticket. Changed from INT to BIGINT.
    Id BIGINT NOT NULL IDENTITY(1,1),
    -- Reference to the account ID of the supervisor. Changed to BIGINT.
    SupervisorAccountId BIGINT NULL,
    -- Reference to the grade ID relevant to the ticket. Changed to BIGINT.
    GradeId BIGINT NULL,
    -- Reference to the class ID relevant to the ticket. Changed to BIGINT.
    ClassId BIGINT NULL,
    -- Reference to the session ID relevant to the ticket. Changed to BIGINT.
    SessionId BIGINT NULL,
    -- Reference to the account ID of the subordinate (the one the ticket is about). Changed to BIGINT.
    SubordinateAccountId BIGINT NULL,
    -- Reference to the ticket type ID from `TicketType`. Changed to BIGINT.
    TicketTypeId BIGINT NULL,
    -- Status of the subordinate ticket (e.g., 'New', 'Resolved'). Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_SubordinateTicket PRIMARY KEY (Id)
);
;

-- dbo.StudentExtension: Extension table for student-specific attributes.
CREATE TABLE dbo.StudentExtension (
    -- Primary key: Reference to the student's account ID from the `Account` table. Changed to BIGINT.
    AccountId BIGINT NOT NULL,
    -- Flag indicating if the student is a team leader (0=No, 1=Yes).
    IsLeader BIT NOT NULL DEFAULT 0,
    -- Reference to the class ID the student belongs to. Changed to BIGINT.
    ClassId BIGINT NULL,
    -- Status of the student extension record. Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_StudentExtension PRIMARY KEY (AccountId)
);
;

-- dbo.ReviewerSupervisorExtension: Extension table for reviewer/supervisor-specific attributes.
CREATE TABLE dbo.ReviewerSupervisorExtension (
    -- Primary key: Reference to the reviewer/supervisor's account ID. Changed to BIGINT.
    AccountId BIGINT NOT NULL,
    -- Optional: Reference to the class ID they are assigned to review/supervise. Changed to BIGINT.
    AssignedClassId BIGINT NULL,
    -- Status of the extension record. Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_ReviewerSupervisorExtension PRIMARY KEY (AccountId)
);
;

-- dbo.CapstoneSupervisorExtension: Extension table for capstone project supervisor-specific attributes.
CREATE TABLE dbo.CapstoneSupervisorExtension (
    -- Primary key: Reference to the capstone supervisor's account ID. Changed to BIGINT.
    AccountId BIGINT NOT NULL,
    -- Status of the extension record. Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_CapstoneSupervisorExtension PRIMARY KEY (AccountId)
);
;

-- dbo.SuperAdminExtension: Extension table for super admin-specific attributes.
CREATE TABLE dbo.SuperAdminExtension (
    -- Primary key: Reference to the super admin's account ID. Changed to BIGINT.
    AccountId BIGINT NOT NULL,
    -- Status of the extension record. Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,

    CONSTRAINT PK_SuperAdminExtension PRIMARY KEY (AccountId)
);
;


--AdmissionTables

-- =====================================================
-- 1. SECTION TABLE
-- =====================================================
-- This table defines our exam subjects. Every exam question will belong
-- to one of these sections, which helps with organization and scoring.
-- Example: English, Math, Arabic, Software
-- =====================================================
-- dbo.AccountType: Lookup table for different types of user accounts.



CREATE TABLE [dbo].[Section] (
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [SectionName] NVARCHAR(100) NOT NULL,
    
    CONSTRAINT [PK_Section] PRIMARY KEY ([Id]),
    CONSTRAINT [UQ_Section_SectionName] UNIQUE ([SectionName])
);


-- =====================================================
-- 2. EXAM QUESTIONS TABLE (ExamQuestion)
-- =====================================================
-- This table is our question bank. It stores each question, its four choices,
-- the correct answer, and which subject it belongs to.
-- =====================================================
CREATE TABLE [dbo].[ExamQuestion] (
    [Id] BIGINT IDENTITY(1,1) NOT NULL,     
    [QuestionTitle] NVARCHAR(MAX) NOT NULL, -- The actual question text       ex:(What's the capital of france?)
    [Choice1] NVARCHAR(MAX) NOT NULL,		-- First multiple choice option   ex:(Paris)
    [Choice2] NVARCHAR(MAX) NOT NULL,		-- Second multiple choice option  ex:(Egypt)
    [Choice3] NVARCHAR(MAX) NOT NULL,		-- Third multiple choice option
    [Choice4] NVARCHAR(MAX) NOT NULL,		-- Fourth multiple choice option
    [CorrectAnswer] NVARCHAR(MAX) NOT NULL,	-- The correct answer text        ex:(Paris)
    [SectionId] BIGINT NOT NULL,			-- Foreign key to Section table
    
    CONSTRAINT [PK_ExamQuestion] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_ExamQuestion_Section] FOREIGN KEY ([SectionId]) 
        REFERENCES [dbo].[Section] ([Id]) ON DELETE CASCADE,

    CONSTRAINT [CK_ExamQuestion_CorrectAnswer] 
	CHECK ([CorrectAnswer] IN ([Choice1], [Choice2], [Choice3], [Choice4])
    )
);



-- =====================================================
-- 3. STUDENT EXAM ANSWERS TABLE (StudentExamAnswer)
-- =====================================================
-- This table tracks the specific answer a student chose for each question.
-- This allows us to re-evaluate scores later if needed.
-- =====================================================
CREATE TABLE [dbo].[StudentExamAnswer] (
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [AccountId] BIGINT NOT NULL,             -- Foreign key to Accounts table (Student role)
    [ExamId] BIGINT NOT NULL,				 -- Foreign key to ExamQuestions table
    [ChoosedAnswer] NVARCHAR(MAX) NOT NULL,	 -- Student's chosen answer (can be "0", "1", "2", "3" or actual text)
    [Score] BIT NOT NULL DEFAULT 0,			 -- Whether the answer is correct (calculated by backend)
    
    CONSTRAINT [PK_StudentExamAnswer] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_StudentExamAnswer_Account] FOREIGN KEY ([AccountId]) 
        REFERENCES [dbo].[Account] ([Id]) ON DELETE CASCADE,

    CONSTRAINT [FK_StudentExamAnswer_ExamQuestion] FOREIGN KEY ([ExamId]) 
        REFERENCES [dbo].[ExamQuestion] ([Id]) ON DELETE CASCADE,

    CONSTRAINT [UQ_StudentExamAnswer_AccountExam] UNIQUE ([AccountId], [ExamId])
);


-- =====================================================
-- 4. STUDENT EXAM RESULTS TABLE (StudentExamResult)
-- =====================================================
-- This table stores the final, aggregated scores for each student by subject.
-- This data is calculated from the StudentExamAnswer table
-- =====================================================

CREATE TABLE [dbo].[StudentExamResult] (
    [AccountId] BIGINT NOT NULL,               -- Foreign key to Accounts table (Student) - Primary Key
    [ExamArabicScore] INT NOT NULL DEFAULT 0,  -- Arabic section score (0-15) 
    [ExamEnglishScore] INT NOT NULL DEFAULT 0, -- English section score (0-15) 
    [ExamMathScore] INT NOT NULL DEFAULT 0,	   -- Math section score (0-15) 
    [ExamSoftwareScore] INT NOT NULL DEFAULT 0,-- Software section score (0-15)EY ([AccountId]), 
    										    
    CONSTRAINT [PK_StudentExamResult] PRIMARY KEY ([AccountId]),
    CONSTRAINT [FK_StudentExamResult_Account] FOREIGN KEY ([AccountId]) 
        REFERENCES [dbo].[Account] ([Id]) ON DELETE CASCADE,
    CONSTRAINT [CK_StudentExamResult_ArabicScore] CHECK ([ExamArabicScore] >= 0 AND [ExamArabicScore] <= 15),
    CONSTRAINT [CK_StudentExamResult_EnglishScore] CHECK ([ExamEnglishScore] >= 0 AND [ExamEnglishScore] <= 15),
    CONSTRAINT [CK_StudentExamResult_MathScore] CHECK ([ExamMathScore] >= 0 AND [ExamMathScore] <= 15),
    CONSTRAINT [CK_StudentExamResult_SoftwareScore] CHECK ([ExamSoftwareScore] >= 0 AND [ExamSoftwareScore] <= 15)
);

-- =====================================================
-- 5. INTERVIEW SCORES TABLE (InterviewScore)
-- =====================================================
-- This table allows us to store multiple interview scores for a student,
-- each from a different interviewer.
-- =====================================================
CREATE TABLE [dbo].[InterviewScore] (
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [AccountId] BIGINT NOT NULL,      -- Foreign key to Accounts table (Student being scored)
    [InterviewerId] BIGINT NOT NULL,  -- Foreign key to Accounts table (Interviewer giving the score)
    [Score] DECIMAL(5,2) NOT NULL,	  -- Interview score (typically 0-100 or similar scale)
    
    CONSTRAINT [PK_InterviewScore] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_InterviewScore_Student_Account] FOREIGN KEY ([AccountId]) 
        REFERENCES [dbo].[Account] ([Id]) ON DELETE CASCADE, -- ده المسار اللي هنخليه يمسح تلقائي

    CONSTRAINT [FK_InterviewScore_Admin_Account] FOREIGN KEY ([InterviewerId]) 
        REFERENCES [dbo].[Account] ([Id]) ON DELETE NO ACTION -- ده المسار اللي هنوقفه
);

-- dbo.AdmissionProfile: Stores admission-specific attributes for accounts.
CREATE TABLE dbo.AdmissionProfile (
    -- Primary key: Reference to the account ID from the `Account` table. Changed to BIGINT.
    AccountId BIGINT NOT NULL,
    -- Date of birth of the applicant/student.
    DateOfBirth DATE NULL,
    -- Location of the applicant/student. Converted to NVARCHAR(MAX).
    Location NVARCHAR(MAX) NULL,
    -- Phone number of the applicant/student. Converted to NVARCHAR(MAX).
    PhoneNumber NVARCHAR(MAX) NULL,
    -- Score from the software interview.
    SoftwareInterviewScore DECIMAL(5,2) NULL,
    -- Score from the math interview.
    MathInterviewScore DECIMAL(5,2) NULL,
    -- Score from the English interview.
    EnglishInterviewScore DECIMAL(5,2) NULL,
    -- Score from the Arabic interview.
    ArabicInterviewScore DECIMAL(5,2) NULL,
    -- Name of the student. Converted to NVARCHAR(MAX).
    StudentName NVARCHAR(MAX) NULL,
    -- Student's math score.
    MathScore DECIMAL(5,2) NULL,
    -- Student's English score.
    EnglishScore DECIMAL(5,2) NULL,
    -- Student's third preparatory year score.
    ThirdPrepScore DECIMAL(5,2) NULL,
    -- Flag indicating if the acceptance letter has been received.
    IsAcceptanceLetterReceived BIT NOT NULL DEFAULT 0,
    -- Status of the admission profile record. Changed to BIGINT.
    StatusId BIGINT NOT NULL DEFAULT 1,
	-- HasOnlineTrainingCourses
	HasOnlineTrainingCourses BIT NOT NULL  DEFAULT 0,
	-- HasICDLLicense
	HasICDLLicense BIT not null DEFAULT 0,
	--	HasLaptop
	HasLaptop BIT NOT NULL DEFAULT 0,

    CONSTRAINT PK_AdmissionProfile PRIMARY KEY (AccountId)
);
;

-- Notifications table: Updated ID and AccountId to BIGINT.
CREATE TABLE Notifications (
    -- Primary key: Unique identifier for a notification. Changed from INT to BIGINT.
    ID BIGINT IDENTITY(1,1) PRIMARY KEY,
    -- Reference to the account ID of the recipient. Changed from INT to BIGINT.
    AccountId BIGINT,
    -- Title of the notification. Converted to NVARCHAR(MAX).
    Title NVARCHAR(MAX) NOT NULL,
    -- Message of the notification. Converted to NVARCHAR(MAX).
    [Message] NVARCHAR(MAX) NOT NULL,
    -- Read status of the notification. Changed to BIGINT.
    Read_statusID BIGINT DEFAULT 0,
    -- Creation timestamp of the notification.
    CreatedAt DATETIME DEFAULT GETDATE(),
	
);

PRINT 'New tables created successfully.';

-- =====================================================
-- 3. ADD FOREIGN KEY CONSTRAINTS
-- Added after all tables are created to ensure references exist.
-- =====================================================

PRINT 'Adding foreign key constraints...';

-- Foreign key constraint for the renamed `Roles` table and updated BIGINT ID.
ALTER TABLE dbo.Account
ADD CONSTRAINT FK_Account_Roles FOREIGN KEY (RoleId) REFERENCES dbo.Roles(Id);
;

-- All other foreign key constraints are updated to BIGINT and the `Roles` table name.
ALTER TABLE dbo.Login
ADD CONSTRAINT FK_Login_Account FOREIGN KEY (AccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.Login
ADD CONSTRAINT FK_Login_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Notifications
ADD CONSTRAINT FK_Notifications_Account FOREIGN KEY (AccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.EmploymentRequests
ADD CONSTRAINT FK_EmploymentRequests_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Grade
ADD CONSTRAINT FK_Grade_AdminAccount FOREIGN KEY (AdminAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.Grade
ADD CONSTRAINT FK_Grade_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Class
ADD CONSTRAINT FK_Class_Grade FOREIGN KEY (GradeId) REFERENCES dbo.Grade(Id);
;

ALTER TABLE dbo.Class
ADD CONSTRAINT FK_Class_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Session
ADD CONSTRAINT FK_Session_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.TicketType
ADD CONSTRAINT FK_TicketType_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Account
ADD CONSTRAINT FK_Account_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Project
ADD CONSTRAINT FK_Project_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Project
ADD CONSTRAINT FK_Project_SupervisorAccount FOREIGN KEY (SupervisorAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.Team
ADD CONSTRAINT FK_Team_TeamLeaderAccount FOREIGN KEY (TeamLeaderAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.Team
ADD CONSTRAINT FK_Team_Class FOREIGN KEY (ClassId) REFERENCES dbo.Class(Id);
;

ALTER TABLE dbo.Team
ADD CONSTRAINT FK_Team_SupervisorAccount FOREIGN KEY (SupervisorAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.Team
ADD CONSTRAINT FK_Team_Project FOREIGN KEY (ProjectId) REFERENCES dbo.Project(Id);
;

ALTER TABLE dbo.Team
ADD CONSTRAINT FK_Team_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.TeamMember
ADD CONSTRAINT FK_TeamMember_Team FOREIGN KEY (TeamId) REFERENCES dbo.Team(Id);
;

ALTER TABLE dbo.TeamMember
ADD CONSTRAINT FK_TeamMember_TeamMemberAccount FOREIGN KEY (TeamMemberAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.TeamMember
ADD CONSTRAINT FK_TeamMember_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Scholarship
ADD CONSTRAINT FK_Scholarship_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Task
ADD CONSTRAINT FK_Task_Grade FOREIGN KEY (GradeId) REFERENCES dbo.Grade(Id);
;

ALTER TABLE dbo.Task
ADD CONSTRAINT FK_Task_AdminAccount FOREIGN KEY (AdminAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.Task
ADD CONSTRAINT FK_Task_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.StudentTask
ADD CONSTRAINT FK_StudentTask_StudentAccount FOREIGN KEY (StudentAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.StudentTask
ADD CONSTRAINT FK_StudentTask_Task FOREIGN KEY (TaskId) REFERENCES dbo.Task(Id);
;

ALTER TABLE dbo.StudentTask
ADD CONSTRAINT FK_StudentTask_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.Report
ADD CONSTRAINT FK_Report_SubmitterAccount FOREIGN KEY (SubmitterAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.Report
ADD CONSTRAINT FK_Report_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.SubordinateTicket
ADD CONSTRAINT FK_SubordinateTicket_SupervisorAccount FOREIGN KEY (SupervisorAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.SubordinateTicket
ADD CONSTRAINT FK_SubordinateTicket_Grade FOREIGN KEY (GradeId) REFERENCES dbo.Grade(Id);
;

ALTER TABLE dbo.SubordinateTicket
ADD CONSTRAINT FK_SubordinateTicket_Class FOREIGN KEY (ClassId) REFERENCES dbo.Class(Id);
;

ALTER TABLE dbo.SubordinateTicket
ADD CONSTRAINT FK_SubordinateTicket_Session FOREIGN KEY (SessionId) REFERENCES dbo.Session(Id);
;

ALTER TABLE dbo.SubordinateTicket
ADD CONSTRAINT FK_SubordinateTicket_SubordinateAccount FOREIGN KEY (SubordinateAccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.SubordinateTicket
ADD CONSTRAINT FK_SubordinateTicket_TicketType FOREIGN KEY (TicketTypeId) REFERENCES dbo.TicketType(Id);
;

ALTER TABLE dbo.SubordinateTicket
ADD CONSTRAINT FK_SubordinateTicket_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.StudentExtension
ADD CONSTRAINT FK_StudentExtension_Account FOREIGN KEY (AccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.StudentExtension
ADD CONSTRAINT FK_StudentExtension_Class FOREIGN KEY (ClassId) REFERENCES dbo.Class(Id);
;

ALTER TABLE dbo.StudentExtension
ADD CONSTRAINT FK_StudentExtension_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.ReviewerSupervisorExtension
ADD CONSTRAINT FK_ReviewerSupervisorExtension_Account FOREIGN KEY (AccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.ReviewerSupervisorExtension
ADD CONSTRAINT FK_ReviewerSupervisorExtension_Class FOREIGN KEY (AssignedClassId) REFERENCES dbo.Class(Id);
;

ALTER TABLE dbo.ReviewerSupervisorExtension
ADD CONSTRAINT FK_ReviewerSupervisorExtension_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.CapstoneSupervisorExtension
ADD CONSTRAINT FK_CapstoneSupervisorExtension_Account FOREIGN KEY (AccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.CapstoneSupervisorExtension
ADD CONSTRAINT FK_CapstoneSupervisorExtension_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.SuperAdminExtension
ADD CONSTRAINT FK_SuperAdminExtension_Account FOREIGN KEY (AccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.SuperAdminExtension
ADD CONSTRAINT FK_SuperAdminExtension_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

ALTER TABLE dbo.AdmissionProfile
ADD CONSTRAINT FK_AdmissionProfile_Account FOREIGN KEY (AccountId) REFERENCES dbo.Account(Id);
;

ALTER TABLE dbo.AdmissionProfile
ADD CONSTRAINT FK_AdmissionProfile_Status FOREIGN KEY (StatusId) REFERENCES dbo.Status(Id);
;

-- =====================================================
-- 6. ADMISSION PROFILE TABLE MODIFICATIONS
-- =====================================================
-- Purpose: Add new fields to existing AdmissionProfile table
-- Note: This table already exists in the main database
-- These are required for our admission system workflow.
-- =====================================================

-- Add new fields for admission system functionality
-- We'll add the new columns first
ALTER TABLE [dbo].[AdmissionProfile] ADD
    [ParentPhoneNumber] NVARCHAR(20) NULL,
    [PreviousSchoolType] NVARCHAR(MAX) NULL,
    [MinistryExamPercentage] DECIMAL(5,2) NOT NULL DEFAULT 0.0, -- from 0 - 100
    [ParentOccupation] NVARCHAR(MAX) NULL, --Doctor
    [City] NVARCHAR(MAX) NULL,
    [District] NVARCHAR(MAX) NULL,
    [StreetName] NVARCHAR(MAX) NULL,
    [BuildingNo] NVARCHAR(MAX) NULL, --222
    [BirthCertificatePath] NVARCHAR(MAX) NULL,
    [SuccessReportPath] NVARCHAR(MAX) NULL,
    [TuitionFeeReceiptPath] NVARCHAR(MAX) NULL,
    [PreferencesSheetPath] NVARCHAR(MAX) NULL,
    CONSTRAINT [CK_AdmissionProfile_MinistryExamPercentage]
    CHECK ([MinistryExamPercentage] >= 0.0 AND [MinistryExamPercentage] <= 100.0);
PRINT 'Foreign key constraints added successfully.';

-- =====================================================
-- 4. INSERT DUMMY DATA
-- Data is inserted in an order that respects conceptual dependencies.
-- IDs are auto-generated.
-- =====================================================

PRINT 'Inserting dummy data...';

-- Insert data into the Status table. OrderNo starts at 10, increases by 10.
INSERT INTO dbo.Status (StatusName, BusinessEntity, OrderNo)
VALUES
('Active', 'General', 10),
('Inactive', 'General', 20),
('Not Started', 'Task', 30),
('Pending', 'Task, Project, AdmissionProfile', 40),
('Completed', 'Task, Project', 50),
('Rejected', 'AdmissionProfile, EmploymentRequests', 60),
('Approved', 'AdmissionProfile, EmploymentRequests', 70),
('Read', 'Notification', 80),
('UnRead', 'Notification', 90);
;

-- Insert data into the Roles table (formerly AccountType). OrderNo starts at 10, increases by 10.
INSERT INTO dbo.Roles (RoleName, OrderNo, BusinessEntity)
VALUES
('SuperAdmin', 10, 'General'),
('Admin', 20, 'General'),
('Teacher', 30, 'General'),
('Student', 40, 'Task'),
('Reviewer', 50, 'ReviewerSupervisorExtension'),
('StaffAdmin', 70, 'General'),
('Engineer', 60, 'Task');
;

-- Insert data into the Account table, referencing Roles and Status.
INSERT INTO dbo.Account (NationalId, PasswordHash, Email, Phone, RoleId, FullNameEN, FullNameAR, IsActive, StatusId)
VALUES
('29501011111111', 'hashed_pass_sa', 'superadmin@elsewedy.com', '01012345678', 1, 'Super Admin User', 'مدير النظام', 1, 1),
('29602022222222', 'hashed_pass_a', 'admin@elsewedy.com', '01123456789', 2, 'Admin User', 'مسؤول النظام', 1, 1),
('29804043336666', 'hashed_pass_e1', 'engineer1@elsewedy.com', '01068745439', 6, 'Yara Yasser', 'يارا ياسر', 1, 1),
('29703033333333', 'hashed_pass_t1', 'teacher1@elsewedy.com', '01234567890', 3, 'John Doe', 'جون دو', 1, 1),
('29703034444444', 'hashed_pass_t2', 'teacher2@elsewedy.com', '01234567891', 3, 'Jane Smith', 'جين سميث', 1, 1),
('29804045555555', 'hashed_pass_s1', 'student1@elsewedy.com', '01543210987', 4, 'Ahmed Mohamed', 'أحمد محمد', 1, 1),
('29804046666666', 'hashed_pass_s2', 'student2@elsewedy.com', '01098765432', 4, 'Fatma Ali', 'فاطمة علي', 1, 1),
('29905057777777', 'hashed_pass_r1', 'reviewer1@elsewedy.com', '01155555555', 5, 'Reviewer One', 'مقيم واحد', 1, 1);
;

-- Insert dummy data for other tables
INSERT INTO dbo.Login (AccountId, Email, PasswordHash, StatusId)
VALUES
(1, 'superadmin@elsewedy.com', 'hashed_pass_sa', 1),
(2, 'admin@elsewedy.com', 'hashed_pass_a', 1),
(3, 'engineer1@elsewedy.com', 'hashed_pass_e1', 1),
(4, 'teacher1@elsewedy.com', 'hashed_pass_t1', 1),
(6, 'student1@elsewedy.com', 'hashed_pass_s1', 1);
;

INSERT INTO dbo.Achievements (Title, Description, ImageUrl)
VALUES
('Honor Roll', 'Recognizes students with exceptional academic performance.', 'http://example.com/honor-roll.jpg'),
('Perfect Attendance', 'Awarded to students with no absences during the semester.', 'http://example.com/attendance.png');
;

INSERT INTO dbo.EmploymentRequests (CompanyName, LinkedInUrl, CompanyEmail, CompanyPhone, Address, Specialization, Amount, OwnerName, OwnerPhone, OwnerEmail, EmploymentType, StatusId)
VALUES
('Innovatech Solutions', 'https://www.linkedin.com/company/innovatech', 'info@innovatech.com', '555-1234', '123 Tech Park', 'Software Engineering', '5000-7000 EGP', 'Omar Hassan', '555-1235', 'omar.hassan@innovatech.com', 'Full-time', 4),
('Global Dynamics', 'https://www.linkedin.com/company/global-dynamics', 'hr@globaldynamics.com', '555-4321', '456 Business Plaza', 'Data Science', 'Internship', 'Amira El-Sayed', '555-4322', 'amira.elsayed@globaldynamics.com', 'Internship', 1);
;

INSERT INTO dbo.Grade (GradeName, AdminAccountId, StatusId)
VALUES
('Grade 10', 2, 1),
('Grade 11', 2, 1);
;

INSERT INTO dbo.Class (ClassName, GradeId, StatusId)
VALUES
('10-A', 1, 1),
('11-B', 2, 1);
;

INSERT INTO dbo.Session (SessionNo, FromDate, ToDate, StatusId, Note)
VALUES
(1, '2025-09-01', '2026-06-30', 1, 'Academic Year 2025-2026'),
(2, '2026-09-01', '2027-06-30', 1, 'Academic Year 2026-2027');
;

-- Insert data into the TicketType table. OrderNo starts at 10, increases by 10.
INSERT INTO dbo.TicketType (TicketTypeName, OrderNo, BusinessEntity, StatusId)
VALUES
('Absence', 10, 'Behaviour', 1),
('Late', 20, 'Behaviour', 1);
;

INSERT INTO dbo.EmailSettings (SmtpServer, SmtpPort, SmtpUsername, SmtpPassword, SenderEmail)
VALUES
('smtp.example.com', 587, 'user@example.com', 'password123', 'noreply@elsewedy.com'),
('smtp.mailservice.net', 465, 'admin@mailservice.net', 'securepass', 'admin@elsewedy.com');
;

INSERT INTO dbo.Project (NameEN, ProjectDescription, SupervisorAccountId, StatusId)
VALUES
('Capstone Project 2025', 'Development of a new student management system.', 3, 4),
('AI in Education', 'Research on the impact of AI tools in the classroom.', 4, 1);
;

INSERT INTO dbo.Team (TeamName, TeamLeaderAccountId, ClassId, SupervisorAccountId, ProjectId, StatusId)
VALUES
('The Innovators', 6, 1, 3, 1, 1),
('Future Coders', NULL, 2, 4, 2, 1);
;

INSERT INTO dbo.TeamMember (TeamId, TeamMemberAccountId, TeamMemberDescription, StatusId)
VALUES
(1, 6, 'Team Leader', 1),
(1, 7, 'Developer', 1),
(2, 6, 'Research Assistant', 1);
;

INSERT INTO dbo.Scholarship (ScholarshipName, Amount, ProviderName, StartDate, EndDate, StatusId)
VALUES
('Elsewedy Foundation Scholarship', 50000.00, 'Elsewedy Foundation', '2025-09-01', '2026-08-31', 1),
('Tech Innovator Grant', 10000.00, 'Tech Corp', '2025-10-01', '2026-09-30', 1);
;

INSERT INTO dbo.Task (TaskName, TaskDescription, AssignedToID, AssignedByID, DueDate, TaskDeadline, GradeId, AdminAccountId, StatusId)
VALUES
('Database Design Document', 'Design the database schema for the new system.', 6, 2, '2025-12-01', '2025-12-01 17:00:00', 1, 2, 1),
('Front-end Prototype', 'Create a UI prototype for the student dashboard.', 7, 2, '2025-12-15', '2025-12-15 17:00:00', 1, 2, 1),
('System Audit', 'Review all user accounts and permissions.', 2, 1, '2025-12-10', '2025-12-10 17:00:00', NULL, NULL, 5),
('Prepare Lesson Plan', 'Create the lesson plan for the next semester.', 4, 2, '2025-11-20', '2025-11-20 17:00:00', NULL, NULL, 5),
('Lab Equipment Setup', 'Install and configure lab equipment.', 3, 2, '2025-11-25', '2025-11-25 17:00:00', NULL, NULL, 5);
;

INSERT INTO dbo.StudentTask (StudentAccountId, TaskId, IsCompleted, CompletedAt, StatusId)
VALUES
(6, 1, 1, '2025-11-28 10:00:00', 5),
(7, 2, 0, NULL, 1);
;

INSERT INTO dbo.Report (Title, ReportMessage, SubmitterAccountId, StatusId)
VALUES
('Classroom Feedback', 'The projectors in classroom 101 are not working correctly.', 6, 1),
('Bug Report', 'Found a bug on the login page.', 7, 1);
;

INSERT INTO dbo.SubordinateTicket (SupervisorAccountId, GradeId, ClassId, SubordinateAccountId, TicketTypeId, StatusId)
VALUES
(3, 1, 1, 6, 1, 1),
(4, 2, 2, 7, 2, 1);
;

INSERT INTO dbo.StudentExtension (AccountId, IsLeader, ClassId, StatusId)
VALUES
(6, 1, 1, 1),
(7, 0, 1, 1);
;

INSERT INTO dbo.ReviewerSupervisorExtension (AccountId, AssignedClassId, StatusId)
VALUES
(8, 1, 1);
;

INSERT INTO dbo.CapstoneSupervisorExtension (AccountId, StatusId)
VALUES
(3, 1),
(4, 1);
;

INSERT INTO dbo.SuperAdminExtension (AccountId, StatusId)
VALUES
(1, 1);
;

-- AdmissionInsert
INSERT INTO [dbo].[Section] ([SectionName]) VALUES 
    ('English'),
    ('MathEN'), 
	('MathAR'), 
    ('Arabic'),
    ('Software');

INSERT INTO dbo.AdmissionProfile (AccountId, DateOfBirth, Location, PhoneNumber, StudentName, StatusId)
VALUES
(6, '2005-05-15', 'Cairo', '01012345678', 'Ahmed Mohamed', 1),
(7, '2006-03-22', 'Giza', '01098765432', 'Fatma Ali', 1);
;

INSERT INTO dbo.Notifications (AccountId, Title, [Message], Read_statusID)
VALUES
(6, 'Welcome!', 'Welcome to the Elsewedy School System.', 8),
(2, 'New Task Assigned', 'SuperAdmin has assigned you the task: System Audit.', 9),
(1, 'Task Completed', 'Admin has completed the task: System Audit.', 9),
(4, 'New Task Assigned', 'Admin has assigned you the task: Prepare Lesson Plan.', 9),
(2, 'Task Completed', 'Teacher1 has completed the task: Prepare Lesson Plan.', 9),
(3, 'New Task Assigned', 'Admin has assigned you the task: Lab Equipment Setup.', 9),
(7, 'Task Assigned', 'You have a new task: Front-end Prototype.', 9);
;

PRINT 'Dummy data inserted successfully.';

-- =====================================================
-- 5. SELECT QUERIES
-- Select all data from each table to preview the results.
-- =====================================================

PRINT 'Selecting all data from tables...';

SELECT * FROM dbo.Status;
SELECT * FROM dbo.Roles;
SELECT * FROM dbo.Account;
SELECT * FROM dbo.Login;
SELECT * FROM dbo.Achievements;
SELECT * FROM dbo.EmploymentRequests;
SELECT * FROM dbo.Grade;
SELECT * FROM dbo.Class;
SELECT * FROM dbo.Session;
SELECT * FROM dbo.TicketType;
SELECT * FROM dbo.EmailSettings;
SELECT * FROM dbo.Project;
SELECT * FROM dbo.Team;
SELECT * FROM dbo.TeamMember;
SELECT * FROM dbo.Scholarship;
SELECT * FROM dbo.Task;
SELECT * FROM dbo.StudentTask;
SELECT * FROM dbo.Report;
SELECT * FROM dbo.SubordinateTicket;
SELECT * FROM dbo.StudentExtension;
SELECT * FROM dbo.ReviewerSupervisorExtension;
SELECT * FROM dbo.CapstoneSupervisorExtension;
SELECT * FROM dbo.SuperAdminExtension;
SELECT * FROM dbo.AdmissionProfile;
SELECT * FROM dbo.Notifications;
SELECT * FROM dbo.InterviewScore;
SELECT * FROM dbo.ExamQuestion;
SELECT * FROM dbo.Section;
SELECT * FROM dbo.StudentExamAnswer;
SELECT * FROM dbo.StudentExamResult;


PRINT 'Database setup completed successfully!';

