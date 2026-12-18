DROP DATABASE IF EXISTS campussphere;
CREATE DATABASE campussphere;
USE campussphere;

SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS view_sponsor_contributions;
DROP VIEW IF EXISTS view_event_registered_attendees;
DROP VIEW IF EXISTS view_club_active_members;

DROP TABLE IF EXISTS EVENT_EQUIPMENT_CHECKOUT;
DROP TABLE IF EXISTS EVENT_SPONSORSHIP;
DROP TABLE IF EXISTS EVENT_REGISTRATION;
DROP TABLE IF EXISTS CLUB_LEADERSHIP_TENURE;
DROP TABLE IF EXISTS CLUB_MEMBERSHIP;
DROP TABLE IF EXISTS BUDGET_LINE_ITEM;
DROP TABLE IF EXISTS BUDGET_REQUEST;
DROP TABLE IF EXISTS EVENT;
DROP TABLE IF EXISTS STUDENT_CONTACT;
DROP TABLE IF EXISTS CLUB;
DROP TABLE IF EXISTS EVENT_EQUIPMENT;
DROP TABLE IF EXISTS EXECUTIVE_BOARD_POSITION;
DROP TABLE IF EXISTS SPONSOR;
DROP TABLE IF EXISTS STUDENT;
DROP TABLE IF EXISTS VENUE;
DROP TABLE IF EXISTS FACULTY_ADVISOR;
SET FOREIGN_KEY_CHECKS = 1;


-- 1. FACULTY_ADVISOR
CREATE TABLE FACULTY_ADVISOR (
    faculty_id              VARCHAR(20)     NOT NULL,
    employee_code           VARCHAR(30)     NOT NULL,
    official_email          VARCHAR(100)    NOT NULL,
    title                   VARCHAR(15)     DEFAULT 'Prof.',
    first_name              VARCHAR(50)     NOT NULL,
    last_name               VARCHAR(50)     NOT NULL,
    department_name         VARCHAR(80)     NOT NULL,
    building_name           VARCHAR(60)     NOT NULL,
    floor_number            INT             NOT NULL,
    room_number             VARCHAR(20)     NOT NULL,
    phone_number            VARCHAR(20)     NOT NULL,
    designation             VARCHAR(40)     NOT NULL,

    CONSTRAINT pk_faculty_advisor PRIMARY KEY (faculty_id),
    CONSTRAINT uk_faculty_emp_code UNIQUE (employee_code),
    CONSTRAINT uk_faculty_email UNIQUE (official_email),
    CONSTRAINT chk_faculty_designation CHECK (
        designation IN ('Assistant Professor', 'Associate Professor', 'Professor', 'Dean')
    )
);

-- 2. VENUE
CREATE TABLE VENUE (
    venue_id                VARCHAR(20)     NOT NULL,
    venue_name              VARCHAR(80)     NOT NULL,
    campus_block            VARCHAR(40)     NOT NULL,
    floor_level             INT             NOT NULL,
    seating_capacity        INT             NOT NULL,
    venue_type              VARCHAR(30)     NOT NULL,
    has_av_projector        BOOLEAN         DEFAULT TRUE NOT NULL,
    has_air_conditioning    BOOLEAN         DEFAULT TRUE NOT NULL,
    venue_status            VARCHAR(25)     DEFAULT 'Operational' NOT NULL,

    CONSTRAINT pk_venue PRIMARY KEY (venue_id),
    CONSTRAINT uk_venue_name UNIQUE (venue_name),
    CONSTRAINT chk_venue_capacity CHECK (seating_capacity > 0),
    CONSTRAINT chk_venue_type CHECK (
        venue_type IN ('Auditorium', 'Conference_Hall', 'Classroom_Cluster', 'Open_Air_Theatre', 'Sports_Complex')
    ),
    CONSTRAINT chk_venue_status CHECK (
        venue_status IN ('Operational', 'Under_Maintenance')
    )
);

-- 3. STUDENT
CREATE TABLE STUDENT (
    student_id               VARCHAR(20)    NOT NULL,
    roll_number              VARCHAR(30)    NOT NULL,
    institutional_email      VARCHAR(100)   NOT NULL,
    first_name               VARCHAR(50)    NOT NULL,
    last_name                VARCHAR(50)    NOT NULL,
    academic_department      VARCHAR(80)    NOT NULL,
    graduation_year          INT            NOT NULL,
    active_enrollment_status VARCHAR(20)    DEFAULT 'Active' NOT NULL,

    CONSTRAINT pk_student PRIMARY KEY (student_id),
    CONSTRAINT uk_student_roll UNIQUE (roll_number),
    CONSTRAINT uk_student_email UNIQUE (institutional_email),
    CONSTRAINT chk_student_email_domain CHECK (institutional_email LIKE '%@university.edu'),
    CONSTRAINT chk_student_grad_year CHECK (graduation_year >= 2024),
    CONSTRAINT chk_student_enrollment CHECK (
        active_enrollment_status IN ('Active', 'Graduated', 'Suspended')
    )
);

-- 4. SPONSOR
CREATE TABLE SPONSOR (
    sponsor_id              VARCHAR(20)     NOT NULL,
    company_name            VARCHAR(100)    NOT NULL,
    registration_tax_id     VARCHAR(40)     NOT NULL,
    industry_domain         VARCHAR(50)     NOT NULL,
    corporate_website       VARCHAR(150),
    contact_person_name     VARCHAR(80)     NOT NULL,
    official_email          VARCHAR(100)    NOT NULL,
    phone_number            VARCHAR(25)     NOT NULL,

    CONSTRAINT pk_sponsor PRIMARY KEY (sponsor_id),
    CONSTRAINT uk_sponsor_company UNIQUE (company_name),
    CONSTRAINT uk_sponsor_tax_id UNIQUE (registration_tax_id)
);

-- 5. EXECUTIVE_BOARD_POSITION
CREATE TABLE EXECUTIVE_BOARD_POSITION (
    position_id             VARCHAR(20)     NOT NULL,
    position_title          VARCHAR(50)     NOT NULL,
    role_tier               VARCHAR(30)     NOT NULL,
    role_responsibilities   TEXT,
    has_financial_authority BOOLEAN         DEFAULT FALSE NOT NULL,

    CONSTRAINT pk_board_position PRIMARY KEY (position_id),
    CONSTRAINT uk_board_pos_title UNIQUE (position_title),
    CONSTRAINT chk_board_pos_tier CHECK (
        role_tier IN ('Executive_Lead', 'Sub_Committee_Head')
    )
);

-- 6. EVENT_EQUIPMENT
CREATE TABLE EVENT_EQUIPMENT (
    equipment_id              VARCHAR(20)   NOT NULL,
    asset_tag                 VARCHAR(30)   NOT NULL,
    equipment_name            VARCHAR(80)   NOT NULL,
    equipment_category        VARCHAR(35)   NOT NULL,
    equipment_condition       VARCHAR(25)   DEFAULT 'Good' NOT NULL,
    storage_facility_location VARCHAR(80)   NOT NULL,

    CONSTRAINT pk_event_equipment PRIMARY KEY (equipment_id),
    CONSTRAINT uk_equipment_asset_tag UNIQUE (asset_tag),
    CONSTRAINT chk_equipment_category CHECK (
        equipment_category IN ('Wireless_Mic', 'PA_Audio_System', 'Stage_Lighting', 'High_Lumen_Projector', 'Power_Distribution')
    ),
    CONSTRAINT chk_equipment_condition CHECK (
        equipment_condition IN ('Excellent', 'Good', 'Maintenance_Needed')
    )
);

-- 7. CLUB
CREATE TABLE CLUB (
    club_id                 VARCHAR(20)     NOT NULL,
    club_name               VARCHAR(100)    NOT NULL,
    club_email              VARCHAR(100)    NOT NULL,
    category                VARCHAR(30)     NOT NULL,
    established_date        DATE            NOT NULL,
    faculty_id              VARCHAR(20)     NOT NULL,
    charter_status          VARCHAR(20)     DEFAULT 'Active' NOT NULL,
    total_allocated_budget  DECIMAL(12, 2)  DEFAULT 0.00 NOT NULL,

    CONSTRAINT pk_club PRIMARY KEY (club_id),
    CONSTRAINT uk_club_name UNIQUE (club_name),
    CONSTRAINT uk_club_email UNIQUE (club_email),
    CONSTRAINT fk_club_advisor FOREIGN KEY (faculty_id)
        REFERENCES FACULTY_ADVISOR(faculty_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_club_category CHECK (
        category IN ('Technical', 'Cultural', 'Sports', 'Social_Outreach', 'Academic_Honor')
    ),
    CONSTRAINT chk_club_charter_status CHECK (
        charter_status IN ('Active', 'Probation', 'Dormant', 'Revoked')
    ),
    CONSTRAINT chk_club_budget CHECK (total_allocated_budget >= 0.00)
);

-- 8. STUDENT_CONTACT
CREATE TABLE STUDENT_CONTACT (
    student_id              VARCHAR(20)     NOT NULL,
    contact_number          VARCHAR(20)     NOT NULL,
    contact_label           VARCHAR(20)     DEFAULT 'Personal',

    CONSTRAINT pk_student_contact PRIMARY KEY (student_id, contact_number),
    CONSTRAINT fk_student_contact_parent FOREIGN KEY (student_id)
        REFERENCES STUDENT(student_id)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- 9. EVENT
CREATE TABLE EVENT (
    event_id                VARCHAR(20)     NOT NULL,
    club_id                 VARCHAR(20)     NOT NULL,
    venue_id                VARCHAR(20)     NOT NULL,
    event_title             VARCHAR(120)    NOT NULL,
    event_type              VARCHAR(40)     NOT NULL,
    start_datetime          DATETIME        NOT NULL,
    end_datetime            DATETIME        NOT NULL,
    max_attendee_capacity   INT             NOT NULL,
    approval_status         VARCHAR(25)     DEFAULT 'Draft' NOT NULL,
    ticket_fee_usd          DECIMAL(8, 2)   DEFAULT 0.00 NOT NULL,

    CONSTRAINT pk_event PRIMARY KEY (event_id),
    CONSTRAINT fk_event_club FOREIGN KEY (club_id)
        REFERENCES CLUB(club_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_event_venue FOREIGN KEY (venue_id)
        REFERENCES VENUE(venue_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_event_time_window CHECK (end_datetime > start_datetime),
    CONSTRAINT chk_event_capacity CHECK (max_attendee_capacity > 0),
    CONSTRAINT chk_event_ticket_fee CHECK (ticket_fee_usd >= 0.00),
    CONSTRAINT chk_event_approval_status CHECK (
        approval_status IN ('Draft', 'Faculty_Pending', 'Dean_Approved', 'Rejected', 'Completed', 'Cancelled')
    )
);

-- 10. BUDGET_REQUEST
CREATE TABLE BUDGET_REQUEST (
    request_id              VARCHAR(20)     NOT NULL,
    club_id                 VARCHAR(20)     NOT NULL,
    event_id                VARCHAR(20)     NULL,
    submission_date         DATE            NOT NULL,
    total_requested_amount  DECIMAL(12, 2)  NOT NULL,
    approved_amount         DECIMAL(12, 2)  DEFAULT 0.00 NOT NULL,
    disbursement_status     VARCHAR(25)     DEFAULT 'Submitted' NOT NULL,
    justification_note      TEXT            NOT NULL,

    CONSTRAINT pk_budget_request PRIMARY KEY (request_id),
    CONSTRAINT fk_budget_club FOREIGN KEY (club_id)
        REFERENCES CLUB(club_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_budget_event FOREIGN KEY (event_id)
        REFERENCES EVENT(event_id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_budget_requested_amount CHECK (total_requested_amount > 0.00),
    CONSTRAINT chk_budget_approved_amount CHECK (
        approved_amount >= 0.00 AND approved_amount <= total_requested_amount
    ),
    CONSTRAINT chk_budget_disbursement_status CHECK (
        disbursement_status IN ('Submitted', 'Under_Review', 'Fully_Approved', 'Partially_Approved', 'Disbursed', 'Rejected')
    )
);

-- 11. BUDGET_LINE_ITEM
CREATE TABLE BUDGET_LINE_ITEM (
    request_id              VARCHAR(20)     NOT NULL,
    item_sequence_no        INT             NOT NULL,
    item_category           VARCHAR(30)     NOT NULL,
    item_description        VARCHAR(255)    NOT NULL,
    unit_cost_usd           DECIMAL(10, 2)  NOT NULL,
    requested_quantity      INT             DEFAULT 1 NOT NULL,

    CONSTRAINT pk_budget_line_item PRIMARY KEY (request_id, item_sequence_no),
    CONSTRAINT fk_line_item_request FOREIGN KEY (request_id)
        REFERENCES BUDGET_REQUEST(request_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_line_item_cost CHECK (unit_cost_usd > 0.00),
    CONSTRAINT chk_line_item_quantity CHECK (requested_quantity >= 1),
    CONSTRAINT chk_line_item_category CHECK (
        item_category IN ('AV_Rental', 'Refreshments', 'Guest_Honorarium', 'Printing_Banners', 'Prize_Pool', 'Logistics')
    )
);

-- 12. CLUB_MEMBERSHIP
CREATE TABLE CLUB_MEMBERSHIP (
    student_id              VARCHAR(20)     NOT NULL,
    club_id                 VARCHAR(20)     NOT NULL,
    join_date               DATE            NOT NULL,
    membership_status       VARCHAR(20)     DEFAULT 'Active' NOT NULL,
    membership_role_type    VARCHAR(30)     DEFAULT 'General_Member' NOT NULL,

    CONSTRAINT pk_club_membership PRIMARY KEY (student_id, club_id),
    CONSTRAINT fk_mem_student FOREIGN KEY (student_id)
        REFERENCES STUDENT(student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_mem_club FOREIGN KEY (club_id)
        REFERENCES CLUB(club_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_mem_status CHECK (
        membership_status IN ('Active', 'Alumni', 'Resigned', 'Suspended')
    ),
    CONSTRAINT chk_mem_role_type CHECK (
        membership_role_type IN ('General_Member', 'Committee_Volunteer', 'Senior_Member')
    )
);

-- 13. CLUB_LEADERSHIP_TENURE
CREATE TABLE CLUB_LEADERSHIP_TENURE (
    tenure_id               VARCHAR(20)     NOT NULL,
    student_id              VARCHAR(20)     NOT NULL,
    club_id                 VARCHAR(20)     NOT NULL,
    position_id             VARCHAR(20)     NOT NULL,
    academic_year           VARCHAR(10)     NOT NULL,
    start_date              DATE            NOT NULL,
    end_date                DATE            NOT NULL,
    appointment_status      VARCHAR(20)     DEFAULT 'Active' NOT NULL,

    CONSTRAINT pk_leadership_tenure PRIMARY KEY (tenure_id),
    CONSTRAINT uk_student_term_limit UNIQUE (student_id, academic_year),
    CONSTRAINT uk_club_position_term UNIQUE (club_id, position_id, academic_year),
    CONSTRAINT fk_tenure_student FOREIGN KEY (student_id)
        REFERENCES STUDENT(student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_tenure_club FOREIGN KEY (club_id)
        REFERENCES CLUB(club_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_tenure_position FOREIGN KEY (position_id)
        REFERENCES EXECUTIVE_BOARD_POSITION(position_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tenure_dates CHECK (end_date > start_date),
    CONSTRAINT chk_tenure_status CHECK (
        appointment_status IN ('Active', 'Term_Completed', 'Relieved')
    )
);

-- 14. EVENT_REGISTRATION
CREATE TABLE EVENT_REGISTRATION (
    registration_id         VARCHAR(20)     NOT NULL,
    student_id              VARCHAR(20)     NOT NULL,
    event_id                VARCHAR(20)     NOT NULL,
    registration_timestamp  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_receipt_no      VARCHAR(40)     NULL,
    check_in_status         VARCHAR(20)     DEFAULT 'Registered' NOT NULL,
    feedback_rating         INT             NULL,

    CONSTRAINT pk_event_registration PRIMARY KEY (registration_id),
    CONSTRAINT uk_student_event_registration UNIQUE (student_id, event_id),
    CONSTRAINT fk_reg_student FOREIGN KEY (student_id)
        REFERENCES STUDENT(student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_reg_event FOREIGN KEY (event_id)
        REFERENCES EVENT(event_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_reg_checkin_status CHECK (
        check_in_status IN ('Registered', 'Checked_In', 'Absent', 'Cancelled')
    ),
    CONSTRAINT chk_reg_feedback CHECK (
        feedback_rating IS NULL OR (feedback_rating BETWEEN 1 AND 5)
    )
);

-- 15. EVENT_SPONSORSHIP
CREATE TABLE EVENT_SPONSORSHIP (
    contract_id             VARCHAR(20)     NOT NULL,
    sponsor_id              VARCHAR(20)     NOT NULL,
    event_id                VARCHAR(20)     NOT NULL,
    sponsorship_tier        VARCHAR(25)     NOT NULL,
    pledged_amount_usd      DECIMAL(10, 2)  NOT NULL,
    deliverable_terms       TEXT            NOT NULL,
    payment_status          VARCHAR(25)     DEFAULT 'Pledged' NOT NULL,

    CONSTRAINT pk_event_sponsorship PRIMARY KEY (contract_id),
    CONSTRAINT uk_sponsor_event UNIQUE (sponsor_id, event_id),
    CONSTRAINT fk_spons_partner FOREIGN KEY (sponsor_id)
        REFERENCES SPONSOR(sponsor_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_spons_event FOREIGN KEY (event_id)
        REFERENCES EVENT(event_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_spons_pledged_amt CHECK (pledged_amount_usd > 0.00),
    CONSTRAINT chk_spons_tier CHECK (
        sponsorship_tier IN ('Title', 'Platinum', 'Gold', 'Silver', 'Bronze', 'In_Kind')
    ),
    CONSTRAINT chk_spons_payment_status CHECK (
        payment_status IN ('Pledged', 'Invoiced', 'Paid_Full', 'Defaulted')
    )
);

-- 16. EVENT_EQUIPMENT_CHECKOUT
CREATE TABLE EVENT_EQUIPMENT_CHECKOUT (
    checkout_id             VARCHAR(20)     NOT NULL,
    equipment_id            VARCHAR(20)     NOT NULL,
    event_id                VARCHAR(20)     NOT NULL,
    checkout_timestamp      DATETIME        NOT NULL,
    return_timestamp        DATETIME        NULL,
    receiving_officer_id    VARCHAR(20)     NOT NULL,
    return_condition        VARCHAR(25)     DEFAULT 'Good',

    CONSTRAINT pk_equipment_checkout PRIMARY KEY (checkout_id),
    CONSTRAINT fk_chk_equipment FOREIGN KEY (equipment_id)
        REFERENCES EVENT_EQUIPMENT(equipment_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_chk_event FOREIGN KEY (event_id)
        REFERENCES EVENT(event_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_chk_officer FOREIGN KEY (receiving_officer_id)
        REFERENCES STUDENT(student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_chkout_return_time CHECK (
        return_timestamp IS NULL OR return_timestamp >= checkout_timestamp
    ),
    CONSTRAINT chk_chkout_return_condition CHECK (
        return_condition IS NULL OR return_condition IN ('Excellent', 'Good', 'Damaged', 'Maintenance_Needed')
    )
);


CREATE VIEW view_club_active_members AS
SELECT c.club_id, c.club_name, COUNT(m.student_id) AS total_active_members
FROM CLUB c
LEFT JOIN CLUB_MEMBERSHIP m ON c.club_id = m.club_id AND m.membership_status = 'Active'
GROUP BY c.club_id, c.club_name;

CREATE VIEW view_event_registered_attendees AS
SELECT e.event_id, e.event_title, e.max_attendee_capacity, COUNT(r.registration_id) AS total_registered_attendees
FROM EVENT e
LEFT JOIN EVENT_REGISTRATION r ON e.event_id = r.event_id AND r.check_in_status <> 'Cancelled'
GROUP BY e.event_id, e.event_title, e.max_attendee_capacity;

CREATE VIEW view_sponsor_contributions AS
SELECT s.sponsor_id, s.company_name, COALESCE(SUM(es.pledged_amount_usd), 0.00) AS total_contributed_sponsorship
FROM SPONSOR s
LEFT JOIN EVENT_SPONSORSHIP es ON s.sponsor_id = es.sponsor_id
GROUP BY s.sponsor_id, s.company_name;


INSERT INTO FACULTY_ADVISOR VALUES
('FAC-101', 'EMP-7011', 'harsh.bansal@university.edu', 'Prof.', 'Harsh', 'Bansal', 'Computer Science', 'Turing Block', 3, 'TB-302', '0172-228101', 'Professor'),
('FAC-102', 'EMP-7024', 'anita.sharma@university.edu', 'Dr.', 'Anita', 'Sharma', 'Electronics & Comm.', 'Aryabhata Wing', 2, 'AW-214', '0172-228102', 'Associate Professor'),
('FAC-103', 'EMP-7089', 'rajesh.kumar@university.edu', 'Dr.', 'Rajesh', 'Kumar', 'Mechanical Engg.', 'Babbage Hall', 1, 'BH-105', '0172-228103', 'Assistant Professor');

INSERT INTO VENUE VALUES
('VEN-201', 'Raman Central Auditorium', 'Academic Block A', 1, 450, 'Auditorium', TRUE, TRUE, 'Operational'),
('VEN-202', 'Newton Smart Hall', 'Science Complex', 2, 120, 'Conference_Hall', TRUE, TRUE, 'Operational'),
('VEN-203', 'Open Air Amphitheatre', 'Student Activity Zone', 0, 800, 'Open_Air_Theatre', FALSE, FALSE, 'Operational');

INSERT INTO STUDENT VALUES
('STU-1001', '2510992940', 'shivam.garg@university.edu', 'Shivam', 'Garg', 'Computer Science', 2026, 'Active'),
('STU-1002', '2510992527', 'daksh.thakur@university.edu', 'Daksh', 'Thakur', 'Computer Science', 2026, 'Active'),
('STU-1003', '2510992811', 'priya.verma@university.edu', 'Priya', 'Verma', 'Electronics & Comm.', 2025, 'Active'),
('STU-1004', '2510992144', 'rohit.sharma@university.edu', 'Rohit', 'Sharma', 'Mechanical Engg.', 2027, 'Active');

INSERT INTO STUDENT_CONTACT VALUES
('STU-1001', '9816011111', 'Personal'),
('STU-1001', '9816099999', 'Emergency'),
('STU-1002', '9816022222', 'Personal'),
('STU-1003', '9816033333', 'Personal'),
('STU-1004', '9816044444', 'Personal');

INSERT INTO SPONSOR VALUES
('SPN-301', 'Google Developers Group', 'TAX-IN-88901', 'Software / Cloud', 'https://developers.google.com', 'Vikram Malhotra', 'vikram@gdg.org', '9876543210'),
('SPN-302', 'Red Bull Campus Energy', 'TAX-AT-44120', 'Beverages & Sports', 'https://redbull.com', 'Simran Kaur', 'simran@redbull.in', '9876543211'),
('SPN-303', 'Intel Innovation Labs', 'TAX-US-99321', 'Hardware & Semiconductors', 'https://intel.com', 'David Miller', 'david.miller@intel.com', '9876543212');

INSERT INTO EXECUTIVE_BOARD_POSITION VALUES
('POS-01', 'President', 'Executive_Lead', 'Overall society governance and university liaison', TRUE),
('POS-02', 'Vice President', 'Executive_Lead', 'Operational logistics and event oversight', TRUE),
('POS-03', 'Treasurer', 'Executive_Lead', 'Financial budgeting and invoice reconciliation', TRUE),
('POS-04', 'Technical Head', 'Sub_Committee_Head', 'Code repos and technical workshop delivery', FALSE);

INSERT INTO EVENT_EQUIPMENT VALUES
('EQP-401', 'AST-MIC-01', 'Shure Wireless Collar Mic Kit', 'Wireless_Mic', 'Excellent', 'Store Room B-12'),
('EQP-402', 'AST-PA-05', 'JBL EON 15-inch PA Active Speaker', 'PA_Audio_System', 'Good', 'Store Room B-12'),
('EQP-403', 'AST-PRJ-02', 'Epson 6000-Lumen Laser Projector', 'High_Lumen_Projector', 'Excellent', 'AV Locker 04');

INSERT INTO CLUB VALUES
('CLB-501', 'Google Developer Student Club', 'gdsc@university.edu', 'Technical', '2021-08-15', 'FAC-101', 'Active', 2500.00),
('CLB-502', 'Robotics and AI Society', 'robotics@university.edu', 'Technical', '2020-01-10', 'FAC-102', 'Active', 3200.00),
('CLB-503', 'Rangmanch Cultural Drama Society', 'rangmanch@university.edu', 'Cultural', '2019-09-01', 'FAC-103', 'Active', 1800.00);

INSERT INTO EVENT VALUES
('EVT-601', 'CLB-501', 'VEN-201', 'Campus Hackathon: AI Innovate 2026', 'Hackathon', '2026-11-20 09:00:00', '2026-11-21 18:00:00', 300, 'Dean_Approved', 0.00),
('EVT-602', 'CLB-502', 'VEN-202', 'Autonomous Drone Flight Workshop', 'Technical_Workshop', '2026-12-05 10:00:00', '2026-12-05 16:00:00', 100, 'Dean_Approved', 5.00),
('EVT-603', 'CLB-503', 'VEN-203', 'Annual Inter-College Theatre Fest', 'Cultural_Fest', '2026-12-12 17:00:00', '2026-12-12 22:00:00', 600, 'Draft', 0.00);

INSERT INTO BUDGET_REQUEST VALUES
('REQ-701', 'CLB-501', 'EVT-601', '2026-10-15', 1200.00, 1000.00, 'Fully_Approved', 'Funding for Hackathon prizes & meals'),
('REQ-702', 'CLB-502', 'EVT-602', '2026-11-01', 500.00, 450.00, 'Fully_Approved', 'Drone spare propellers and motor kit');

INSERT INTO BUDGET_LINE_ITEM VALUES
('REQ-701', 1, 'Prize_Pool', 'Cash Prize for 1st Place AI Innovate Team', 500.00, 1),
('REQ-701', 2, 'Refreshments', 'Boxed lunch meals for judges', 10.00, 30),
('REQ-701', 3, 'Printing_Banners', 'Welcome stage backdrop and banners', 100.00, 2),
('REQ-702', 1, 'Logistics', 'Quadcopter test motors & sensors', 45.00, 10);

INSERT INTO CLUB_MEMBERSHIP VALUES
('STU-1001', 'CLB-501', '2024-09-01', 'Active', 'Senior_Member'),
('STU-1001', 'CLB-502', '2024-10-05', 'Active', 'General_Member'),
('STU-1002', 'CLB-501', '2024-09-15', 'Active', 'Committee_Volunteer'),
('STU-1003', 'CLB-502', '2023-08-20', 'Active', 'Senior_Member'),
('STU-1004', 'CLB-503', '2025-01-10', 'Active', 'General_Member');

INSERT INTO CLUB_LEADERSHIP_TENURE VALUES
('TEN-801', 'STU-1001', 'CLB-501', 'POS-01', '2024-2025', '2024-08-01', '2025-05-31', 'Active'),
('TEN-802', 'STU-1003', 'CLB-502', 'POS-02', '2024-2025', '2024-08-01', '2025-05-31', 'Active');

INSERT INTO EVENT_REGISTRATION VALUES
('REG-901', 'STU-1001', 'EVT-601', '2026-11-02 11:30:00', NULL, 'Checked_In', 5),
('REG-902', 'STU-1002', 'EVT-601', '2026-11-03 14:15:00', NULL, 'Checked_In', 5),
('REG-903', 'STU-1003', 'EVT-601', '2026-11-04 09:20:00', NULL, 'Registered', NULL),
('REG-904', 'STU-1001', 'EVT-602', '2026-11-10 16:45:00', 'RCP-2026-881', 'Registered', NULL);

INSERT INTO EVENT_SPONSORSHIP VALUES
('CON-501', 'SPN-301', 'EVT-601', 'Title', 1500.00, 'Title branding on posters, keynote slot, API credits', 'Paid_Full'),
('CON-502', 'SPN-302', 'EVT-601', 'Gold', 600.00, 'Energy drink sampling station and branded lanyards', 'Paid_Full'),
('CON-503', 'SPN-303', 'EVT-602', 'Platinum', 800.00, 'Hardware kits and Intel mentor support', 'Pledged');

INSERT INTO EVENT_EQUIPMENT_CHECKOUT VALUES
('CHK-01', 'EQP-401', 'EVT-601', '2026-11-20 08:00:00', '2026-11-21 19:30:00', 'STU-1001', 'Excellent'),
('CHK-02', 'EQP-402', 'EVT-601', '2026-11-20 08:00:00', '2026-11-21 19:30:00', 'STU-1001', 'Good'),
('CHK-03', 'EQP-403', 'EVT-602', '2026-12-05 09:00:00', NULL, 'STU-1003', 'Good');


-- ##############################################################################
-- PART 5: PHASE 4 STORED PROGRAMS (2 CURSORS, 2 PROCEDURES, 2 FUNCTIONS, 2 TRIGGERS)
-- ##############################################################################

-- 1. CURSOR PROGRAM 1: sp_cursor_club_charter_audit
DROP PROCEDURE IF EXISTS sp_cursor_club_charter_audit;
DELIMITER $$

CREATE PROCEDURE sp_cursor_club_charter_audit()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_club_id VARCHAR(20);
    DECLARE v_club_name VARCHAR(100);
    DECLARE v_status VARCHAR(20);
    DECLARE v_active_cnt INT DEFAULT 0;
    DECLARE v_remark VARCHAR(100);
    DECLARE v_err VARCHAR(255);

    DECLARE cur_clubs CURSOR FOR
        SELECT club_id, club_name, charter_status
        FROM CLUB
        ORDER BY club_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        DROP TEMPORARY TABLE IF EXISTS tmp_club_audit;
        SELECT CONCAT('Audit failed: ', v_err) AS error_msg;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_club_audit;
    CREATE TEMPORARY TABLE tmp_club_audit (
        club_id VARCHAR(20),
        club_name VARCHAR(100),
        old_status VARCHAR(20),
        active_members INT,
        new_status VARCHAR(20),
        remark VARCHAR(100)
    );

    START TRANSACTION;
    OPEN cur_clubs;

    read_loop: LOOP
        FETCH cur_clubs INTO v_club_id, v_club_name, v_status;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT COUNT(*) INTO v_active_cnt
        FROM CLUB_MEMBERSHIP
        WHERE club_id = v_club_id AND membership_status = 'Active';

        IF v_status = 'Active' AND v_active_cnt < 5 THEN
            UPDATE CLUB SET charter_status = 'Probation'
            WHERE club_id = v_club_id;
            SET v_remark = 'Below 5 members: moved to Probation';
            INSERT INTO tmp_club_audit VALUES (
                v_club_id, v_club_name, v_status,
                v_active_cnt, 'Probation', v_remark
            );
        ELSEIF v_status = 'Probation' AND v_active_cnt >= 5 THEN
            UPDATE CLUB SET charter_status = 'Active'
            WHERE club_id = v_club_id;
            SET v_remark = 'Quorum met: moved back to Active';
            INSERT INTO tmp_club_audit VALUES (
                v_club_id, v_club_name, v_status,
                v_active_cnt, 'Active', v_remark
            );
        ELSE
            SET v_remark = 'No change needed';
            INSERT INTO tmp_club_audit VALUES (
                v_club_id, v_club_name, v_status,
                v_active_cnt, v_status, v_remark
            );
        END IF;
    END LOOP read_loop;

    CLOSE cur_clubs;
    COMMIT;

    SELECT * FROM tmp_club_audit;
    DROP TEMPORARY TABLE IF EXISTS tmp_club_audit;
END $$

DELIMITER ;


-- 2. CURSOR PROGRAM 2: sp_cursor_sponsorship_reconciliation
DROP PROCEDURE IF EXISTS sp_cursor_sponsorship_reconciliation;
DELIMITER $$

CREATE PROCEDURE sp_cursor_sponsorship_reconciliation()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_event_id VARCHAR(20);
    DECLARE v_title VARCHAR(120);
    DECLARE v_club_id VARCHAR(20);
    DECLARE v_pledged DECIMAL(12, 2) DEFAULT 0.00;
    DECLARE v_paid DECIMAL(12, 2) DEFAULT 0.00;
    DECLARE v_pending DECIMAL(12, 2) DEFAULT 0.00;
    DECLARE v_defaults INT DEFAULT 0;
    DECLARE v_flag VARCHAR(55);
    DECLARE v_err VARCHAR(255);

    DECLARE cur_events CURSOR FOR
        SELECT event_id, event_title, club_id
        FROM EVENT
        WHERE approval_status IN ('Dean_Approved', 'Completed')
        ORDER BY start_datetime;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        DROP TEMPORARY TABLE IF EXISTS tmp_spons_recon;
        SELECT CONCAT('Reconciliation error: ', v_err) AS error_msg;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_spons_recon;
    CREATE TEMPORARY TABLE tmp_spons_recon (
        event_id VARCHAR(20),
        event_title VARCHAR(120),
        club_id VARCHAR(20),
        total_pledged DECIMAL(12, 2),
        total_paid DECIMAL(12, 2),
        pending_amt DECIMAL(12, 2),
        status_remark VARCHAR(55)
    );

    OPEN cur_events;

    evt_loop: LOOP
        FETCH cur_events INTO v_event_id, v_title, v_club_id;
        IF v_done = 1 THEN
            LEAVE evt_loop;
        END IF;

        SELECT
            COALESCE(SUM(pledged_amount_usd), 0.00),
            COALESCE(SUM(CASE WHEN payment_status = 'Paid_Full'
                THEN pledged_amount_usd ELSE 0.00 END), 0.00),
            COALESCE(SUM(CASE WHEN payment_status = 'Defaulted'
                THEN 1 ELSE 0 END), 0)
        INTO v_pledged, v_paid, v_defaults
        FROM EVENT_SPONSORSHIP
        WHERE event_id = v_event_id;

        SET v_pending = v_pledged - v_paid;

        IF v_pledged = 0.00 THEN
            SET v_flag = 'No Sponsors';
        ELSEIF v_defaults > 0 THEN
            SET v_flag = 'Action Needed: Defaulted Sponsor';
        ELSEIF v_pending > 0.00 THEN
            SET v_flag = 'Follow-up: Payment Pending';
        ELSE
            SET v_flag = 'Cleared (100% Paid)';
        END IF;

        INSERT INTO tmp_spons_recon VALUES (
            v_event_id, v_title, v_club_id,
            v_pledged, v_paid, v_pending, v_flag
        );
    END LOOP evt_loop;

    CLOSE cur_events;

    SELECT * FROM tmp_spons_recon;
    DROP TEMPORARY TABLE IF EXISTS tmp_spons_recon;
END $$

DELIMITER ;


-- 3. STORED PROCEDURE 1: sp_register_student_for_event
DROP PROCEDURE IF EXISTS sp_register_student_for_event;
DELIMITER $$

CREATE PROCEDURE sp_register_student_for_event(
    IN  p_reg_id   VARCHAR(20),
    IN  p_stu_id   VARCHAR(20),
    IN  p_evt_id   VARCHAR(20),
    IN  p_receipt  VARCHAR(40),
    OUT p_msg      VARCHAR(150)
)
main_block: BEGIN
    DECLARE v_missing    INT DEFAULT 0;
    DECLARE v_stu_stat   VARCHAR(20);
    DECLARE v_evt_stat   VARCHAR(25);
    DECLARE v_evt_cap    INT DEFAULT 0;
    DECLARE v_ven_cap    INT DEFAULT 0;
    DECLARE v_fee        DECIMAL(8, 2) DEFAULT 0.00;
    DECLARE v_reg_count  INT DEFAULT 0;
    DECLARE v_err        VARCHAR(255);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing = 1;
    DECLARE EXIT HANDLER FOR SQLSTATE '23000'
    BEGIN
        ROLLBACK;
        SET p_msg = 'Failed: Duplicate registration or invalid ID.';
    END;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_msg = CONCAT('SQL Error: ', v_err);
    END;

    START TRANSACTION;

    SET v_missing = 0;
    SELECT active_enrollment_status INTO v_stu_stat
    FROM STUDENT WHERE student_id = p_stu_id;
    IF v_missing = 1 OR v_stu_stat <> 'Active' THEN
        ROLLBACK;
        SET p_msg = 'Rejected: Student not found or not Active.';
        LEAVE main_block;
    END IF;

    SET v_missing = 0;
    SELECT e.approval_status, e.max_attendee_capacity,
           v.seating_capacity, e.ticket_fee_usd
    INTO v_evt_stat, v_evt_cap, v_ven_cap, v_fee
    FROM EVENT e JOIN VENUE v ON e.venue_id = v.venue_id
    WHERE e.event_id = p_evt_id;
    IF v_missing = 1 THEN
        ROLLBACK;
        SET p_msg = 'Rejected: Event ID does not exist.';
        LEAVE main_block;
    END IF;
    IF v_evt_stat <> 'Dean_Approved' THEN
        ROLLBACK;
        SET p_msg = CONCAT('Rejected: Event status is ', v_evt_stat);
        LEAVE main_block;
    END IF;

    SELECT COUNT(*) INTO v_reg_count
    FROM EVENT_REGISTRATION
    WHERE event_id = p_evt_id AND check_in_status <> 'Cancelled';
    IF v_reg_count >= LEAST(v_evt_cap, v_ven_cap) THEN
        ROLLBACK;
        SET p_msg = 'Rejected: Event seats are full.';
        LEAVE main_block;
    END IF;

    IF v_fee > 0.00 AND (p_receipt IS NULL OR TRIM(p_receipt) = '') THEN
        ROLLBACK;
        SET p_msg = 'Rejected: Receipt needed for paid event.';
        LEAVE main_block;
    END IF;

    INSERT INTO EVENT_REGISTRATION (
        registration_id, student_id, event_id,
        registration_timestamp, payment_receipt_no,
        check_in_status, feedback_rating
    ) VALUES (
        p_reg_id, p_stu_id, p_evt_id, NOW(),
        p_receipt, 'Registered', NULL
    );

    COMMIT;
    SET p_msg = CONCAT('Registered ', p_stu_id, ' for ', p_evt_id);
END main_block $$

DELIMITER ;


-- 4. STORED PROCEDURE 2: sp_manage_equipment_checkout
DROP PROCEDURE IF EXISTS sp_manage_equipment_checkout;
DELIMITER $$

CREATE PROCEDURE sp_manage_equipment_checkout(
    IN    p_action    VARCHAR(15),
    INOUT p_chk_id    VARCHAR(20),
    IN    p_eqp_id    VARCHAR(20),
    IN    p_evt_id    VARCHAR(20),
    IN    p_off_id    VARCHAR(20),
    IN    p_ret_cond  VARCHAR(25),
    OUT   p_msg       VARCHAR(150)
)
eqp_block: BEGIN
    DECLARE v_missing  INT DEFAULT 0;
    DECLARE v_cond     VARCHAR(25);
    DECLARE v_open_cnt INT DEFAULT 0;
    DECLARE v_evt_stat VARCHAR(25);
    DECLARE v_old_eqp  VARCHAR(20);
    DECLARE v_old_ret  DATETIME;
    DECLARE v_err      VARCHAR(255);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing = 1;
    DECLARE EXIT HANDLER FOR SQLSTATE '23000'
    BEGIN
        ROLLBACK;
        SET p_msg = 'Error: Invalid ID or duplicate Checkout ID.';
    END;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_msg = CONCAT('SQL Error: ', v_err);
    END;

    START TRANSACTION;

    IF UPPER(p_action) = 'CHECKOUT' THEN
        SET v_missing = 0;
        SELECT equipment_condition INTO v_cond
        FROM EVENT_EQUIPMENT WHERE equipment_id = p_eqp_id;
        IF v_missing = 1 THEN
            ROLLBACK; SET p_msg = 'Rejected: Equipment not found.';
            LEAVE eqp_block;
        END IF;
        IF v_cond = 'Maintenance_Needed' THEN
            ROLLBACK; SET p_msg = 'Rejected: Needs maintenance.';
            LEAVE eqp_block;
        END IF;

        SELECT COUNT(*) INTO v_open_cnt
        FROM EVENT_EQUIPMENT_CHECKOUT
        WHERE equipment_id = p_eqp_id AND return_timestamp IS NULL;
        IF v_open_cnt > 0 THEN
            ROLLBACK; SET p_msg = 'Rejected: Already checked out.';
            LEAVE eqp_block;
        END IF;

        SET v_missing = 0;
        SELECT approval_status INTO v_evt_stat
        FROM EVENT WHERE event_id = p_evt_id;
        IF v_missing = 1 OR v_evt_stat <> 'Dean_Approved' THEN
            ROLLBACK; SET p_msg = 'Rejected: Event not approved.';
            LEAVE eqp_block;
        END IF;

        IF p_chk_id IS NULL OR TRIM(p_chk_id) = '' THEN
            SET p_chk_id = CONCAT(
                'CHK-', DATE_FORMAT(NOW(), '%H%i%s')
            );
        END IF;

        INSERT INTO EVENT_EQUIPMENT_CHECKOUT (
            checkout_id, equipment_id, event_id,
            checkout_timestamp, return_timestamp,
            receiving_officer_id, return_condition
        ) VALUES (
            p_chk_id, p_eqp_id, p_evt_id,
            NOW(), NULL, p_off_id, NULL
        );
        COMMIT;
        SET p_msg = CONCAT('Issued ', p_eqp_id, ' as ', p_chk_id);

    ELSEIF UPPER(p_action) = 'RETURN' THEN
        SET v_missing = 0;
        SELECT equipment_id, return_timestamp
        INTO v_old_eqp, v_old_ret
        FROM EVENT_EQUIPMENT_CHECKOUT
        WHERE checkout_id = p_chk_id;
        IF v_missing = 1 THEN
            ROLLBACK; SET p_msg = 'Rejected: Checkout ID not found.';
            LEAVE eqp_block;
        END IF;
        IF v_old_ret IS NOT NULL THEN
            ROLLBACK; SET p_msg = 'Rejected: Already returned.';
            LEAVE eqp_block;
        END IF;

        IF p_ret_cond IS NULL OR TRIM(p_ret_cond) = '' THEN
            SET p_ret_cond = 'Good';
        END IF;

        UPDATE EVENT_EQUIPMENT_CHECKOUT
        SET return_timestamp = NOW(), return_condition = p_ret_cond
        WHERE checkout_id = p_chk_id;

        IF p_ret_cond IN ('Damaged', 'Maintenance_Needed') THEN
            UPDATE EVENT_EQUIPMENT
            SET equipment_condition = 'Maintenance_Needed'
            WHERE equipment_id = v_old_eqp;
        ELSE
            UPDATE EVENT_EQUIPMENT
            SET equipment_condition = p_ret_cond
            WHERE equipment_id = v_old_eqp;
        END IF;

        COMMIT;
        SET p_msg = CONCAT('Returned ', v_old_eqp, ' (', p_ret_cond, ')');
    ELSE
        ROLLBACK;
        SET p_msg = 'Error: Use CHECKOUT or RETURN.';
    END IF;
END eqp_block $$

DELIMITER ;


-- 5. FUNCTION 1: fn_get_event_remaining_seats
DROP FUNCTION IF EXISTS fn_get_event_remaining_seats;
DELIMITER $$

CREATE FUNCTION fn_get_event_remaining_seats(p_event_id VARCHAR(20))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_cap INT DEFAULT 0;
    DECLARE v_reg INT DEFAULT 0;
    DECLARE v_rem INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR NOT FOUND RETURN -1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN -2;

    IF p_event_id IS NULL OR TRIM(p_event_id) = '' THEN
        RETURN -1;
    END IF;

    SELECT LEAST(e.max_attendee_capacity, v.seating_capacity)
    INTO v_cap
    FROM EVENT e
    JOIN VENUE v ON e.venue_id = v.venue_id
    WHERE e.event_id = p_event_id;

    SELECT COUNT(*) INTO v_reg
    FROM EVENT_REGISTRATION
    WHERE event_id = p_event_id AND check_in_status <> 'Cancelled';

    SET v_rem = GREATEST(0, v_cap - v_reg);
    RETURN v_rem;
END $$

DELIMITER ;


-- 6. FUNCTION 2: fn_get_request_itemized_total
DROP FUNCTION IF EXISTS fn_get_request_itemized_total;
DELIMITER $$

CREATE FUNCTION fn_get_request_itemized_total(p_req_id VARCHAR(20))
RETURNS DECIMAL(12, 2)
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_total  DECIMAL(12, 2) DEFAULT 0.00;

    DECLARE EXIT HANDLER FOR NOT FOUND RETURN -1.00;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN -2.00;

    IF p_req_id IS NULL OR TRIM(p_req_id) = '' THEN
        RETURN -1.00;
    END IF;

    SELECT 1 INTO v_exists
    FROM BUDGET_REQUEST WHERE request_id = p_req_id;

    SELECT COALESCE(
        SUM(ROUND(unit_cost_usd * requested_quantity, 2)), 0.00
    )
    INTO v_total
    FROM BUDGET_LINE_ITEM
    WHERE request_id = p_req_id;

    RETURN v_total;
END $$

DELIMITER ;


-- 7. TRIGGER 1: trg_before_event_insert_validate
DROP TRIGGER IF EXISTS trg_before_event_insert_validate;
DELIMITER $$

CREATE TRIGGER trg_before_event_insert_validate
BEFORE INSERT ON EVENT
FOR EACH ROW
BEGIN
    DECLARE v_club_stat  VARCHAR(20) DEFAULT NULL;
    DECLARE v_ven_stat   VARCHAR(25) DEFAULT NULL;
    DECLARE v_ven_cap    INT DEFAULT 0;
    DECLARE v_clash_cnt  INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

    SELECT charter_status INTO v_club_stat
    FROM CLUB WHERE club_id = NEW.club_id;
    IF v_club_stat IS NULL OR v_club_stat <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BR-06: Only Active clubs can add events.';
    END IF;

    SELECT venue_status, seating_capacity
    INTO v_ven_stat, v_ven_cap
    FROM VENUE WHERE venue_id = NEW.venue_id;
    IF v_ven_stat IS NULL OR v_ven_stat <> 'Operational' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BR-03: Venue is under maintenance.';
    END IF;
    IF NEW.max_attendee_capacity > v_ven_cap THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BR-08: Capacity exceeds venue seats.';
    END IF;

    SELECT COUNT(*) INTO v_clash_cnt
    FROM EVENT
    WHERE venue_id = NEW.venue_id
      AND approval_status NOT IN ('Rejected', 'Cancelled')
      AND NEW.start_datetime < end_datetime
      AND NEW.end_datetime > start_datetime;

    IF v_clash_cnt > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BR-03: Venue already booked at this time.';
    END IF;
END $$

DELIMITER ;


-- 8. TRIGGER 2: trg_after_budget_update_sync
DROP TRIGGER IF EXISTS trg_after_budget_update_sync;
DELIMITER $$

CREATE TRIGGER trg_after_budget_update_sync
AFTER UPDATE ON BUDGET_REQUEST
FOR EACH ROW
BEGIN
    IF OLD.disbursement_status = 'Disbursed' AND (
        NEW.disbursement_status <> 'Disbursed'
        OR NEW.approved_amount <> OLD.approved_amount
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BR-04: Cannot edit after Disbursement.';
    END IF;

    IF NEW.disbursement_status IN (
        'Fully_Approved', 'Partially_Approved', 'Disbursed'
    ) AND NEW.approved_amount <= 0.00 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BR-04: Approved amount must be > 0.';
    END IF;

    IF OLD.disbursement_status <> 'Disbursed'
       AND NEW.disbursement_status = 'Disbursed' THEN
        UPDATE CLUB
        SET total_allocated_budget = total_allocated_budget
                                 + NEW.approved_amount
        WHERE club_id = NEW.club_id;
    END IF;
END $$

DELIMITER ;


SHOW FULL TABLES;
DESCRIBE CLUB;

-- Derived Attribute Queries & Views
SELECT * FROM view_club_active_members;
SELECT * FROM view_event_registered_attendees;
SELECT * FROM view_sponsor_contributions;

SELECT request_id, item_sequence_no, item_description,
       unit_cost_usd, requested_quantity,
       ROUND(unit_cost_usd * requested_quantity, 2) AS estimated_subtotal_usd
FROM BUDGET_LINE_ITEM;

-- Table Population Verification (Row Counts)
SELECT 'FACULTY_ADVISOR' AS table_name, COUNT(*) AS total_records FROM FACULTY_ADVISOR
UNION ALL SELECT 'VENUE', COUNT(*) FROM VENUE
UNION ALL SELECT 'STUDENT', COUNT(*) FROM STUDENT
UNION ALL SELECT 'STUDENT_CONTACT', COUNT(*) FROM STUDENT_CONTACT
UNION ALL SELECT 'SPONSOR', COUNT(*) FROM SPONSOR
UNION ALL SELECT 'EXECUTIVE_BOARD_POSITION', COUNT(*) FROM EXECUTIVE_BOARD_POSITION
UNION ALL SELECT 'EVENT_EQUIPMENT', COUNT(*) FROM EVENT_EQUIPMENT
UNION ALL SELECT 'CLUB', COUNT(*) FROM CLUB
UNION ALL SELECT 'EVENT', COUNT(*) FROM EVENT
UNION ALL SELECT 'BUDGET_REQUEST', COUNT(*) FROM BUDGET_REQUEST
UNION ALL SELECT 'BUDGET_LINE_ITEM', COUNT(*) FROM BUDGET_LINE_ITEM
UNION ALL SELECT 'CLUB_MEMBERSHIP', COUNT(*) FROM CLUB_MEMBERSHIP
UNION ALL SELECT 'CLUB_LEADERSHIP_TENURE', COUNT(*) FROM CLUB_LEADERSHIP_TENURE
UNION ALL SELECT 'EVENT_REGISTRATION', COUNT(*) FROM EVENT_REGISTRATION
UNION ALL SELECT 'EVENT_SPONSORSHIP', COUNT(*) FROM EVENT_SPONSORSHIP
UNION ALL SELECT 'EVENT_EQUIPMENT_CHECKOUT', COUNT(*) FROM EVENT_EQUIPMENT_CHECKOUT;

-- Query 1: Event Scheduling & Governance Report (4-Table JOIN)
SELECT e.event_id, e.event_title, c.club_name, CONCAT(f.first_name, ' ', f.last_name) AS faculty_advisor,
       v.venue_name, v.seating_capacity, e.start_datetime, e.approval_status
FROM EVENT e
JOIN CLUB c ON e.club_id = c.club_id
JOIN FACULTY_ADVISOR f ON c.faculty_id = f.faculty_id
JOIN VENUE v ON e.venue_id = v.venue_id
ORDER BY e.start_datetime;

-- Query 2: Executive Leadership Tenures & Portfolios (3-Table JOIN)
SELECT t.tenure_id, s.roll_number, CONCAT(s.first_name, ' ', s.last_name) AS student_leader,
       c.club_name, p.position_title, t.academic_year, t.appointment_status
FROM CLUB_LEADERSHIP_TENURE t
JOIN STUDENT s ON t.student_id = s.student_id
JOIN CLUB c ON t.club_id = c.club_id
JOIN EXECUTIVE_BOARD_POSITION p ON t.position_id = p.position_id;

-- Query 3: Itemized Budget Breakdown & Reconciliation
SELECT r.request_id, c.club_name, bli.item_sequence_no AS seq, bli.item_description,
       bli.unit_cost_usd, bli.requested_quantity AS qty, ROUND(bli.unit_cost_usd * bli.requested_quantity, 2) AS line_subtotal,
       r.total_requested_amount, r.approved_amount
FROM BUDGET_REQUEST r
JOIN CLUB c ON r.club_id = c.club_id
JOIN BUDGET_LINE_ITEM bli ON r.request_id = bli.request_id
ORDER BY r.request_id, bli.item_sequence_no;

-- Lossless Join Verification Test
SELECT (SELECT COUNT(*) FROM EVENT) AS original_event_tuples,
       (SELECT COUNT(*) FROM EVENT e
        JOIN CLUB c ON e.club_id = c.club_id
        JOIN FACULTY_ADVISOR f ON c.faculty_id = f.faculty_id
        JOIN VENUE v ON e.venue_id = v.venue_id) AS tuples_after_natural_join;


-- 1. CURSOR 1 (sp_cursor_club_charter_audit)
CALL sp_cursor_club_charter_audit();

UPDATE CLUB SET charter_status = 'Active'
WHERE club_id IN ('CLB-501', 'CLB-502', 'CLB-503');

-- 2. CURSOR 2 (sp_cursor_sponsorship_reconciliation)
CALL sp_cursor_sponsorship_reconciliation();

-- 3. STORED PROCEDURE 1 (sp_register_student_for_event)
CALL sp_register_student_for_event('REG-905', 'STU-1002', 'EVT-602', 'RCP-2026-905', @msg1);
SELECT @msg1 AS Valid_Registration;

CALL sp_register_student_for_event('REG-906', 'STU-1002', 'EVT-603', NULL, @msg2);
SELECT @msg2 AS Draft_Event_Blocked;

CALL sp_register_student_for_event('REG-907', 'STU-1002', 'EVT-602', 'RCP-2026-907', @msg3);
SELECT @msg3 AS Duplicate_Caught;

-- 4. STORED PROCEDURE 2 (sp_manage_equipment_checkout)
SET @cid = '';
CALL sp_manage_equipment_checkout('CHECKOUT', @cid, 'EQP-401', 'EVT-602', 'STU-1003', NULL, @m1);
SELECT @cid AS Checkout_ID, @m1 AS Status;

SET @rid = 'CHK-03';
CALL sp_manage_equipment_checkout('RETURN', @rid, NULL, NULL, NULL, 'Damaged', @m2);
SELECT @rid AS Checkout_ID, @m2 AS Status;

-- 5. FUNCTION 1 (fn_get_event_remaining_seats)
SELECT event_id, event_title, max_attendee_capacity,
       fn_get_event_remaining_seats(event_id) AS seats_left
FROM EVENT;

SELECT fn_get_event_remaining_seats('EVT-999') AS invalid_id;

-- 6. FUNCTION 2 (fn_get_request_itemized_total)
SELECT request_id, club_id, total_requested_amount,
       fn_get_request_itemized_total(request_id) AS itemized_sum,
       (total_requested_amount - fn_get_request_itemized_total(request_id)) AS variance
FROM BUDGET_REQUEST;

SELECT fn_get_request_itemized_total('REQ-999') AS missing;

-- 7. TRIGGER 1 (trg_before_event_insert_validate)
INSERT INTO EVENT VALUES
('EVT-604', 'CLB-501', 'VEN-202', 'Cloud Study Jam', 'Technical_Workshop',
 '2026-12-10 14:00:00', '2026-12-10 17:00:00', 80, 'Draft', 0.00);

-- [RUN ALONE - ERROR 1644]: Capacity 250 > 120
INSERT INTO EVENT VALUES
('EVT-605', 'CLB-501', 'VEN-202', 'Mega Summit', 'Seminar',
 '2026-12-11 10:00:00', '2026-12-11 12:00:00', 250, 'Draft', 0.00);

-- [RUN ALONE - ERROR 1644]: Time clash with EVT-602 (Dec 5, 10-16)
INSERT INTO EVENT VALUES
('EVT-606', 'CLB-502', 'VEN-202', 'AI Talk', 'Seminar',
 '2026-12-05 14:00:00', '2026-12-05 18:00:00', 50, 'Draft', 0.00);

-- 8. TRIGGER 2 (trg_after_budget_update_sync)
SELECT club_id, total_allocated_budget FROM CLUB WHERE club_id = 'CLB-501';
UPDATE BUDGET_REQUEST SET disbursement_status = 'Disbursed' WHERE request_id = 'REQ-701';
SELECT club_id, total_allocated_budget FROM CLUB WHERE club_id = 'CLB-501';

-- [RUN ALONE - ERROR 1644]: Try editing Disbursed request
UPDATE BUDGET_REQUEST SET approved_amount = 500.00 WHERE request_id = 'REQ-701';


-- ##############################################################################
-- PART 8: PHASE 3 CONSTRAINT ENFORCEMENT TESTS (HIGHLIGHT ONE LINE AT A TIME)
-- ##############################################################################

-- Duplicate Primary Key (ERROR 1062)
INSERT INTO STUDENT VALUES ('STU-1001', '2510999999', 'test@university.edu', 'Test', 'User', 'CSE', 2026, 'Active');

-- Foreign Key Integrity (ERROR 1452)
INSERT INTO CLUB VALUES ('CLB-999', 'Fake Society', 'fake@university.edu', 'Technical', '2024-01-01', 'FAC-999', 'Active', 0.00);

-- Parent Delete Blocked (ERROR 1451)
DELETE FROM FACULTY_ADVISOR WHERE faculty_id = 'FAC-101';

-- Domain CHECK Email (ERROR 3819)
INSERT INTO STUDENT VALUES ('STU-9999', '2510998888', 'shivam@gmail.com', 'Shivam', 'Garg', 'CSE', 2026, 'Active');

-- Domain CHECK Dates (ERROR 3819)
INSERT INTO EVENT VALUES ('EVT-999', 'CLB-501', 'VEN-201', 'Invalid Event', 'Hackathon', '2026-11-20 18:00:00', '2026-11-20 09:00:00', 100, 'Draft', 0.00);

-- Single Leadership Post per Year BR-07 (ERROR 1062)
INSERT INTO CLUB_LEADERSHIP_TENURE VALUES ('TEN-999', 'STU-1001', 'CLB-502', 'POS-02', '2024-2025', '2024-08-01', '2025-05-31', 'Active');

-- ON DELETE CASCADE Verification
DELETE FROM BUDGET_REQUEST WHERE request_id = 'REQ-701';
