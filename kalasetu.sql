DROP DATABASE IF EXISTS kalasetu_db;
CREATE DATABASE kalasetu_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE kalasetu_db;

CREATE TABLE Artisan_Guild (
    Guild_ID BIGINT PRIMARY KEY,
    Guild_Registration_No VARCHAR(40) NOT NULL UNIQUE,
    Guild_Name VARCHAR(150) NOT NULL,
    Formation_Date DATE,
    Village_Town VARCHAR(100),
    District VARCHAR(100),
    Pincode VARCHAR(10),
    President_Name VARCHAR(120)
);

CREATE TABLE Master_Artisan (
    Artisan_ID BIGINT PRIMARY KEY,
    National_ID_Number VARCHAR(40) NOT NULL UNIQUE,
    First_Name VARCHAR(80) NOT NULL,
    Last_Name VARCHAR(80) NOT NULL,
    Contact_Phone VARCHAR(20),
    State_Of_Origin VARCHAR(80),
    Craft_Experience_Years INT,
    Guild_ID BIGINT NULL,
    CONSTRAINT chk_artisan_exp CHECK (Craft_Experience_Years IS NULL OR Craft_Experience_Years >= 0),
    CONSTRAINT fk_artisan_guild FOREIGN KEY (Guild_ID) REFERENCES Artisan_Guild(Guild_ID)
);

CREATE TABLE Artisan_Skill (
    Artisan_ID BIGINT NOT NULL,
    Skill_Name VARCHAR(100) NOT NULL,
    PRIMARY KEY (Artisan_ID, Skill_Name),
    CONSTRAINT fk_skill_artisan FOREIGN KEY (Artisan_ID) REFERENCES Master_Artisan(Artisan_ID)
);

CREATE TABLE GI_Tag_Registry (
    GI_Tag_Code VARCHAR(40) PRIMARY KEY,
    GI_Craft_Name VARCHAR(150) NOT NULL,
    GI_Class_Number INT,
    Geographical_Region VARCHAR(150),
    Filing_Year INT,
    Status VARCHAR(20) NOT NULL,
    CONSTRAINT chk_gi_status CHECK (Status IN ('Active', 'Under_Review', 'Expired'))
);

CREATE TABLE Artisan_GI_Authorization (
    Artisan_ID BIGINT NOT NULL,
    GI_Tag_Code VARCHAR(40) NOT NULL,
    Authorization_Date DATE NOT NULL,
    License_Expiry_Date DATE NOT NULL,
    Authorized_User_Number VARCHAR(50) NOT NULL UNIQUE,
    PRIMARY KEY (Artisan_ID, GI_Tag_Code),
    CONSTRAINT fk_auth_artisan FOREIGN KEY (Artisan_ID) REFERENCES Master_Artisan(Artisan_ID),
    CONSTRAINT fk_auth_gi FOREIGN KEY (GI_Tag_Code) REFERENCES GI_Tag_Registry(GI_Tag_Code),
    CONSTRAINT chk_auth_dates CHECK (License_Expiry_Date >= Authorization_Date)
);

CREATE TABLE Raw_Material_Batch (
    Batch_ID BIGINT PRIMARY KEY,
    Material_Name VARCHAR(150) NOT NULL,
    Source_Quarry_Location VARCHAR(200),
    Procurement_Date DATE NOT NULL,
    Purity_Grade_Percentage DECIMAL(5,2),
    Batch_Weight_KG DECIMAL(12,3),
    CONSTRAINT chk_purity_range CHECK (Purity_Grade_Percentage IS NULL OR (Purity_Grade_Percentage BETWEEN 0 AND 100)),
    CONSTRAINT chk_batch_weight CHECK (Batch_Weight_KG IS NULL OR Batch_Weight_KG > 0)
);

CREATE TABLE Inspection_Officer (
    Inspector_ID BIGINT PRIMARY KEY,
    Badge_Number VARCHAR(50) NOT NULL UNIQUE,
    Inspector_Name VARCHAR(150) NOT NULL,
    Designation VARCHAR(100),
    Assigned_Region VARCHAR(120)
);

CREATE TABLE Verification_Audit_Log (
    Audit_ID BIGINT PRIMARY KEY,
    Inspector_ID BIGINT NOT NULL,
    Batch_ID BIGINT NOT NULL,
    Audit_Date DATE NOT NULL,
    Compliance_Score INT NOT NULL,
    Audit_Decision VARCHAR(30) NOT NULL,
    CONSTRAINT fk_audit_inspector FOREIGN KEY (Inspector_ID) REFERENCES Inspection_Officer(Inspector_ID),
    CONSTRAINT fk_audit_batch FOREIGN KEY (Batch_ID) REFERENCES Raw_Material_Batch(Batch_ID),
    CONSTRAINT chk_compliance_score CHECK (Compliance_Score BETWEEN 1 AND 100),
    CONSTRAINT chk_audit_decision CHECK (Audit_Decision IN ('Certified_GI', 'Rejected_Substandard', 'Pending_Retest')),
    CONSTRAINT chk_certified_score CHECK (Compliance_Score >= 70 OR Audit_Decision <> 'Certified_GI')
);

CREATE TABLE Handicraft_Item (
    Artifact_ID BIGINT PRIMARY KEY,
    Artisan_ID BIGINT NOT NULL,
    Item_Title VARCHAR(180) NOT NULL,
    Crafting_Technique VARCHAR(150),
    Production_Completion_Date DATE,
    Estimated_Creation_Hours DECIMAL(10,2),
    Base_Valuation_INR DECIMAL(14,2),
    CONSTRAINT fk_item_artisan FOREIGN KEY (Artisan_ID) REFERENCES Master_Artisan(Artisan_ID),
    CONSTRAINT chk_creation_hours CHECK (Estimated_Creation_Hours IS NULL OR Estimated_Creation_Hours >= 0),
    CONSTRAINT chk_base_valuation CHECK (Base_Valuation_INR IS NULL OR Base_Valuation_INR >= 0)
);

CREATE TABLE Item_Material_Usage (
    Artifact_ID BIGINT NOT NULL,
    Batch_ID BIGINT NOT NULL,
    Quantity_Consumed_KG DECIMAL(12,3) NOT NULL,
    Usage_Timestamp DATETIME NOT NULL,
    PRIMARY KEY (Artifact_ID, Batch_ID, Usage_Timestamp),
    CONSTRAINT fk_usage_item FOREIGN KEY (Artifact_ID) REFERENCES Handicraft_Item(Artifact_ID),
    CONSTRAINT fk_usage_batch FOREIGN KEY (Batch_ID) REFERENCES Raw_Material_Batch(Batch_ID),
    CONSTRAINT chk_qty_consumed CHECK (Quantity_Consumed_KG > 0)
);

CREATE TABLE Provenance_Certificate (
    Artifact_ID BIGINT NOT NULL UNIQUE,
    Certificate_Seq_Number INT NOT NULL,
    Unique_Digital_Hash VARCHAR(128) NOT NULL UNIQUE,
    Issuance_Timestamp DATETIME NOT NULL,
    Certification_Tier VARCHAR(30) NOT NULL,
    PRIMARY KEY (Artifact_ID, Certificate_Seq_Number),
    CONSTRAINT fk_cert_item FOREIGN KEY (Artifact_ID) REFERENCES Handicraft_Item(Artifact_ID),
    CONSTRAINT chk_cert_seq CHECK (Certificate_Seq_Number > 0),
    CONSTRAINT chk_cert_tier CHECK (Certification_Tier IN ('Gold_Heritage', 'Authentic_Standard', 'Apprentice_Grade'))
);

CREATE TABLE Exhibition_Gallery (
    Gallery_ID BIGINT PRIMARY KEY,
    Exhibition_Title VARCHAR(180) NOT NULL,
    Building_Name VARCHAR(150),
    City VARCHAR(100),
    Pincode VARCHAR(10),
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Total_Stall_Capacity INT,
    CONSTRAINT chk_stall_cap CHECK (Total_Stall_Capacity IS NULL OR Total_Stall_Capacity > 0),
    CONSTRAINT chk_gallery_dates CHECK (End_Date >= Start_Date)
);

CREATE TABLE Exhibition_Display (
    Artifact_ID BIGINT NOT NULL,
    Gallery_ID BIGINT NOT NULL,
    Stall_Number VARCHAR(30),
    Display_Start_Date DATE NOT NULL,
    Display_End_Date DATE NOT NULL,
    Curator_Evaluation_Notes TEXT,
    PRIMARY KEY (Artifact_ID, Gallery_ID, Display_Start_Date),
    CONSTRAINT fk_disp_item FOREIGN KEY (Artifact_ID) REFERENCES Handicraft_Item(Artifact_ID),
    CONSTRAINT fk_disp_gallery FOREIGN KEY (Gallery_ID) REFERENCES Exhibition_Gallery(Gallery_ID),
    CONSTRAINT chk_disp_dates CHECK (Display_End_Date >= Display_Start_Date)
);

CREATE TABLE Buyer_Collector (
    Buyer_ID BIGINT PRIMARY KEY,
    Buyer_Name VARCHAR(150) NOT NULL,
    Contact_Email VARCHAR(254),
    Buyer_Type VARCHAR(60) NOT NULL
);

CREATE TABLE Buyer_GI_Preference (
    Buyer_ID BIGINT NOT NULL,
    GI_Category VARCHAR(100) NOT NULL,
    PRIMARY KEY (Buyer_ID, GI_Category),
    CONSTRAINT fk_pref_buyer FOREIGN KEY (Buyer_ID) REFERENCES Buyer_Collector(Buyer_ID)
);

CREATE TABLE Provenance_Verification (
    Buyer_ID BIGINT NOT NULL,
    Artifact_ID BIGINT NOT NULL,
    Query_Timestamp DATETIME NOT NULL,
    Verification_Channel VARCHAR(20) NOT NULL,
    PRIMARY KEY (Buyer_ID, Artifact_ID, Query_Timestamp),
    CONSTRAINT fk_ver_buyer FOREIGN KEY (Buyer_ID) REFERENCES Buyer_Collector(Buyer_ID),
    CONSTRAINT fk_ver_item FOREIGN KEY (Artifact_ID) REFERENCES Handicraft_Item(Artifact_ID),
    CONSTRAINT chk_ver_channel CHECK (Verification_Channel IN ('QR Scan', 'NFC Tag', 'Portal Lookup'))
);

INSERT INTO Artisan_Guild VALUES
(1, 'AG-001', 'Punjab Craft Guild', '2010-04-12', 'Patiala', 'Patiala', '147001', 'Harjit Singh'),
(2, 'AG-002', 'Rajasthan Artisan Collective', '2012-06-20', 'Jaipur', 'Jaipur', '302001', 'Meera Devi');

INSERT INTO Master_Artisan VALUES
(101, 'NID-A101', 'Aman', 'Singh', '9876501001', 'Punjab', 12, 1),
(102, 'NID-A102', 'Meera', 'Sharma', '9876501002', 'Rajasthan', 8, 2);

INSERT INTO Artisan_Skill VALUES
(101, 'Phulkari Embroidery'),
(101, 'Hand Stitching'),
(102, 'Blue Pottery');

INSERT INTO GI_Tag_Registry VALUES
('GI-PB-01', 'Phulkari', 17, 'Punjab', 2008, 'Active'),
('GI-RJ-02', 'Jaipur Blue Pottery', 21, 'Rajasthan', 2009, 'Active');

INSERT INTO Artisan_GI_Authorization VALUES
(101, 'GI-PB-01', '2025-01-01', '2028-01-01', 'AUTH-101-PB'),
(102, 'GI-RJ-02', '2025-03-01', '2028-03-01', 'AUTH-102-RJ');

INSERT INTO Raw_Material_Batch VALUES
(201, 'Cotton Thread', 'Amritsar, Punjab', '2026-01-10', 98.50, 50.000),
(202, 'Blue Clay', 'Jaipur, Rajasthan', '2026-02-15', 96.00, 75.000);

INSERT INTO Inspection_Officer VALUES
(301, 'BADGE-301', 'Ravi Kumar', 'Quality Inspector', 'Punjab'),
(302, 'BADGE-302', 'Nisha Rao', 'GI Auditor', 'Rajasthan');

INSERT INTO Verification_Audit_Log VALUES
(401, 301, 201, '2026-01-15', 92, 'Certified_GI'),
(402, 302, 202, '2026-02-20', 88, 'Certified_GI'),
(403, 301, 201, '2026-03-01', 65, 'Pending_Retest');

INSERT INTO Handicraft_Item VALUES
(501, 101, 'Traditional Phulkari Dupatta', 'Phulkari Embroidery', '2026-03-10', 24.50, 8500.00),
(502, 102, 'Blue Pottery Vase', 'Wheel Throwing', '2026-03-18', 12.00, 4200.00);

INSERT INTO Item_Material_Usage VALUES
(501, 201, 1.250, '2026-03-01 10:00:00'),
(501, 201, 0.250, '2026-03-02 10:00:00'),
(502, 202, 2.500, '2026-03-12 11:30:00');

INSERT INTO Provenance_Certificate VALUES
(501, 1, 'HASH-PHULKARI-501', '2026-03-11 12:00:00', 'Gold_Heritage'),
(502, 1, 'HASH-POTTERY-502', '2026-03-19 12:00:00', 'Authentic_Standard');

INSERT INTO Exhibition_Gallery VALUES
(601, 'Punjab Heritage Showcase', 'Kala Bhawan', 'Patiala', '147001', '2026-04-01', '2026-04-05', 20),
(602, 'Crafts of Rajasthan', 'City Art Centre', 'Jaipur', '302001', '2026-04-10', '2026-04-15', 15);

INSERT INTO Exhibition_Display VALUES
(501, 601, 'A-01', '2026-04-01', '2026-04-05', 'Fine embroidery detail'),
(502, 602, 'B-02', '2026-04-10', '2026-04-15', 'Excellent glaze finish');

INSERT INTO Buyer_Collector VALUES
(701, 'Ananya Verma', 'ananya@example.in', 'Collector'),
(702, 'Kabir Mehta', 'kabir@example.in', 'Researcher');

INSERT INTO Buyer_GI_Preference VALUES
(701, 'Phulkari'),
(701, 'Blue Pottery'),
(702, 'Phulkari');

INSERT INTO Provenance_Verification VALUES
(701, 501, '2026-04-02 10:15:00', 'QR Scan'),
(702, 501, '2026-04-02 11:20:00', 'Portal Lookup'),
(701, 502, '2026-04-11 09:30:00', 'NFC Tag');

DROP TRIGGER IF EXISTS trg_audit_before_insert;
DELIMITER $$

CREATE TRIGGER trg_audit_before_insert
BEFORE INSERT ON Verification_Audit_Log
FOR EACH ROW
BEGIN
    DECLARE v_procurement_date DATE;

    SELECT Procurement_Date
    INTO v_procurement_date
    FROM Raw_Material_Batch
    WHERE Batch_ID = NEW.Batch_ID;

    IF v_procurement_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Audit rejected: referenced Raw_Material_Batch does not exist';
    END IF;

    IF NEW.Audit_Date < v_procurement_date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Audit rejected: Audit_Date cannot be earlier than batch Procurement_Date';
    END IF;
END$$

DELIMITER ;

SHOW FULL TABLES WHERE Table_type = 'BASE TABLE';

SELECT
    h.Artifact_ID,
    h.Item_Title,
    CONCAT(m.First_Name, ' ', m.Last_Name) AS Artisan_Name,
    g.Guild_Name,
    p.Unique_Digital_Hash,
    p.Certification_Tier
FROM Handicraft_Item h
JOIN Master_Artisan m ON h.Artisan_ID = m.Artisan_ID
LEFT JOIN Artisan_Guild g ON m.Guild_ID = g.Guild_ID
LEFT JOIN Provenance_Certificate p ON h.Artifact_ID = p.Artifact_ID
ORDER BY h.Artifact_ID;

SELECT
    u.Artifact_ID,
    h.Item_Title,
    b.Material_Name,
    u.Quantity_Consumed_KG,
    a.Audit_Date,
    DATEDIFF(a.Audit_Date, b.Procurement_Date) AS Age_Of_Batch_Days,
    a.Compliance_Score,
    a.Audit_Decision
FROM Item_Material_Usage u
JOIN Handicraft_Item h ON u.Artifact_ID = h.Artifact_ID
JOIN Raw_Material_Batch b ON u.Batch_ID = b.Batch_ID
LEFT JOIN Verification_Audit_Log a ON b.Batch_ID = a.Batch_ID
ORDER BY u.Artifact_ID, a.Audit_Date;

SELECT
    v.Buyer_ID,
    b.Buyer_Name,
    v.Artifact_ID,
    h.Item_Title,
    v.Query_Timestamp,
    v.Verification_Channel
FROM Provenance_Verification v
JOIN Buyer_Collector b ON v.Buyer_ID = b.Buyer_ID
JOIN Handicraft_Item h ON v.Artifact_ID = h.Artifact_ID
ORDER BY v.Query_Timestamp;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'kalasetu_db'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;
```[cite: 2, 13, 17, 18, 20, 26, 47, 52, 53, 54, 57, 64, 68, 69, 75, 76, 77, 78, 79, 81]