CREATE DATABASE AT
CREATE TABLE SCH
(
    ServiceConfirmationHeader VARCHAR(50) NOT NULL,
    EquipmentCode VARCHAR(50),
    ServiceTechnicianCode VARCHAR(20),
    MaterialCode VARCHAR(20),
    MaterialDescription VARCHAR(200),
    HeaderStatusCode VARCHAR(20),
    CreationTimestamp DATETIME2,
    EnergyTypeCode VARCHAR(10),
    CategoryCode VARCHAR(10),
    ProductTypeCode VARCHAR(20),
    ProductType1 VARCHAR(10),
    ProductType2 VARCHAR(10),
    ProductFamilyDescription VARCHAR(50),
    SkillProfileCode VARCHAR(10),
    EquipmentAge INT,
--    LastMaintenanceDate DATE,

    CONSTRAINT PK_SCH
        PRIMARY KEY (ServiceConfirmationHeader)

--    CONSTRAINT FK_SCH_EQ
--        FOREIGN KEY (EquipmentCode)
--        REFERENCES EQ(EquipmentCode),

--    CONSTRAINT FK_SCH_SKILLS
--        FOREIGN KEY (ServiceTechnicianCode)
--        REFERENCES Skills(ServiceTechnicianCode),

--    CONSTRAINT FK_SCH_PROD
--        FOREIGN KEY (MaterialCode)
--        REFERENCES PROD(MaterialCode)
);

CREATE TABLE SCI2
(
    ServiceConfirmationHeader VARCHAR(50) NOT NULL,
    ServiceConfirmationItem   VARCHAR(50) NOT NULL,
    ItemTypeCode              VARCHAR(10),
    ItemCode                  VARCHAR(50),
    ItemDescription           VARCHAR(255),
    StatusCode                VARCHAR(10),
    CreationTimestamp         DATETIME2,
    StartWork                 DATETIME2,
    EndWork                   DATETIME2,
    ActualDuration            INT,
    CONSTRAINT PK_SCI
        PRIMARY KEY
        (
            ServiceConfirmationHeader,
            ServiceConfirmationItem
        ),
--    CONSTRAINT FK_SCI_SCH
--        FOREIGN KEY (ServiceConfirmationHeader)
--        REFERENCES SCH(ServiceConfirmationHeader)
);

CREATE TABLE SCI_E0006Codes
(
    ServiceConfirmationHeaderE0006Codes VARCHAR(50) NOT NULL,
    ServiceConfirmationItemE0006Codes VARCHAR(50) NOT NULL,
    ReasonCode VARCHAR(10),
    ReasonCodeDescription VARCHAR(100),

    CONSTRAINT PK_SCI_E0006Codes
    PRIMARY KEY
    (
        ServiceConfirmationHeaderE0006Codes,
        ServiceConfirmationItemE0006Codes
    )
);

CREATE TABLE EQUIPMENT
(
    EquipmentCode      VARCHAR(50) NOT NULL,
    ProductCode        VARCHAR(50),
    ConstructionYear   INT,
    InstallerCode      VARCHAR(20),
    ManufacturerCode   VARCHAR(10),
    PowerCode          VARCHAR(20),
--    FeukoLastYear      INT,
    WarrantyEndDate    DATE,
    StartUpDate        DATE,
--    WarrantyStartDate  DATE,

    CONSTRAINT PK_EQUIPMENT
        PRIMARY KEY (EquipmentCode)

    --,CONSTRAINT FK_EQUIPMENT_PRODUCT
    --    FOREIGN KEY (ProductCode)
    --    REFERENCES PRODUCT(ProductCode)
);


CREATE TABLE PRODUCT
(
    MaterialCode         VARCHAR(50) NOT NULL,
    EnergyTypeCode       VARCHAR(10),
    ProductFamilyCode    VARCHAR(20),
    ProductTypeCode      VARCHAR(20),
    SkillProfileCode     VARCHAR(10),
    WarengroupCode       VARCHAR(10),
    MaterialDescription  VARCHAR(100),
    PowerMaxKW           INT,
    PowerMinKW           INT,
    PowerMaxLT           INT,
    RefrigerantFluid     VARCHAR(20),

    CONSTRAINT PK_PRODUCT
        PRIMARY KEY (MaterialCode)
);

CREATE TABLE SKILLS
(
    ResourceID   VARCHAR(20) NOT NULL,
    TeamCode     VARCHAR(20),
    SkillCode    VARCHAR(50),
    startDate    DATE

    CONSTRAINT PK_SKILLS
        PRIMARY KEY
        (
            ResourceID,
            SkillCode
        ),
);

CREATE TABLE SCI_ItemCluster (
    ItemCode VARCHAR(20) PRIMARY KEY,
    Description VARCHAR(50)
);

INSERT INTO SCI_ItemCluster (ItemCode, Description)
VALUES
('ZCSC00000001','Maintenance'),
('ZCSC00000023','Travel'),
('ZCSC00000025','Travel'),
('ZCSC00000021','Repair'),
('ZCSC00000026','Travel'),
('ZCSC00000069','Startup'),
('ZCSC00000624','Measurements / Checks'),
('ZCSC00000589','Consumables'),
('ZCSC00000076','Startup'),
('ZCSC00000074','Startup'),
('ZCSC00000627','Measurements / Checks'),
('ZCSC00000002','Maintenance'),
('ZCSC00000592','Consumables'),
('ZCSC00000067','Startup'),
('ZCSC00000594','Consumables'),
('ZCSC00000024','Travel'),
('ZCSC00000073','Startup'),
('ZCSC00000141','Maintenance'),
('ZCSC00000090','Startup'),
('ZCSC00000597','Consumables'),
('ZCSC00000142','Measurements / Checks'),
('ZCSC00000599','Consumables'),
('ZCSC00000082','Startup'),
('ZCSC00000089','Startup'),
('ZCSC00000077','Startup'),
('ZCSC00000617','Other'),
('ZCSC00000609','Consumables'),
('ZCSC00000079','Startup'),
('ZCSC00000065','Startup'),
('ZCSC00000614','Other'),
('ZCSC00000071','Startup'),
('ZCSC00000091','Startup'),
('ZCSC00000075','Startup'),
('ZCSC00000602','Consumables'),
('ZCSC00000092','Startup'),
('ZCSC00000604','Consumables'),
('ZCSC00000150','Startup'),
('ZCSC00000005','Maintenance'),
('ZCSC00000612','Consumables'),
('ZCSC00000070','Startup'),
('ZCSC00000097','Startup'),
('ZCSC00000012','Startup'),
('ZCSC00000521','Maintenance'),
('ZCSC00000081','Startup'),
('ZCSC00000072','Startup'),
('ZCSC00000151','Startup'),
('ZCSC00000607','Consumables'),
('ZCSC00000520','Startup'),
('ZCSC00000514','Startup'),
('ZCSC00000066','Startup'),
('ZCSC00000518','Startup'),
('ZCSC00000098','Startup'),
('ZCSC00000515','Startup'),
('ZCSC00000093','Startup'),
('ZCSC00000014','Other'),
('ZCSC00000129','Startup'),
('ZCSC00000512','Maintenance'),
('ZCSC00000094','Startup'),
('ZCSC00000153','Startup'),
('ZCSC00000096','Startup'),
('ZCSC00000595','Consumables'),
('ZCSC00000523','Startup'),
('ZCSC00000152','Startup'),
('ZCSC00000068','Startup'),
('ZCSC00000046','Travel'),
('ZCSC00000078','Startup'),
('ZCSC00000080','Travel'),
('ZCSC00000531','Startup'),
('ZCSC00000099','Startup'),
('ZCSC00000639','Other'),
('ZCSC00000628','Measurements / Checks'),
('ZCSC00000525','Startup'),
('ZCSC00000529','Startup'),
('ZCSC00000524','Startup'),
('ZCSC00000629','Measurements / Checks'),
('ZCSC00000534','Other'),
('ZCSC00010037','Startup'),
('ZCSC00000522','Other'),
('ZCSC00000528','Startup'),
('ZCSC00000036','Other'),
('ZCSC00000035','Other'),
('ZCSC00000530','Repair'),
('ZCSC00000847','Other'),
('ZCSC00000637','Measurements / Checks'),
('ZCSC00000625','Measurements / Checks'),
('ZCSC00000632','Measurements / Checks'),
('ZCSC00000590','Measurements / Checks'),
('ZCSC00000634','Startup'),
('ZCSC00000532','Consumables'),
('ZCSC00000487','Travel'),
('ZCSC00000110','Travel'),
('ZCSC00000027','Maintenance'),
('ZCSC00000120','Startup'),
('ZCSC00000045','Other'),
('ZCSC00000593','Startup'),
('ZCSC00000608','Startup'),
('ZCSC00000513','Startup'),
('ZCSC00000100','Startup'),
('ZCSC00000102','Startup'),
('ZCSC00000154','Maintenance'),
('ZCSC00000517','Consumables'),
('ZCSC00000034','Other'),
('ZCSC00000598','Consumables'),
('ZCSC00000619','Consumables'),
('ZCSC00000603','Consumables'),
('ZCSC00000586','Measurements / Checks');


CREATE TABLE SCI_ItemTypeCluster (
    ItemTypeCode VARCHAR(10) PRIMARY KEY,
    Description VARCHAR(50)
);

INSERT INTO SCI_ItemTypeCluster (ItemTypeCode, Description)
VALUES
('ZBRK', 'Break'),
('ZRVM', 'Spare parts'),
('ZRVF', 'Spare parts'),
('ZRVO', 'Spare parts'),
('ZRSV', 'Spare parts'),
('ZRVI', 'Spare parts'),
('ZRVB', 'Spare parts'),
('ZPWA', 'Spare parts'),
('ZPRS', 'Presales'),
('ZIND', 'Indirect costs'),
('ZUNP', 'Unproductive hours');