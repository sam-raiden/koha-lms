-- =========================================================
-- KOHA UNIVERSITY LIBRARY DEMO DATA
-- Compatible : Koha 24.x / MariaDB 10.x
-- Institution: Greenfield University Library System
-- Password   : demo1234  (all patron accounts)
-- Sections   :
--   1  Item Types
--   2  Branches
--   3  Patron Categories
--   4  Authorised Values
--   5  Currency
--   6  Budget Periods & Funds
--   7  Vendors  (aqbooksellers)
--   8  Stored Procedures + MARC helper function
--   9  CALL all procedures
--  10  Cleanup
--  11  Verification counts
-- =========================================================

SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE            = '';

-- =========================================================
-- SECTION 1 : ITEM TYPES
-- =========================================================
INSERT INTO itemtypes
  (itemtype, description, rentalcharge, notforloan, defaultreplacecost)
VALUES
  ('BK',     'Book',                0.00, 0, 35.00),
  ('REF',    'Reference',           0.00, 1, 75.00),
  ('JNL',    'Journal/Periodical',  0.00, 1, 50.00),
  ('DVD',    'DVD / Media',         1.00, 0, 25.00),
  ('THESIS', 'Thesis/Dissertation', 0.00, 1,  0.00),
  ('MAP',    'Map / Atlas',         0.00, 1, 20.00)
ON DUPLICATE KEY UPDATE description = VALUES(description);

-- =========================================================
-- SECTION 2 : BRANCHES
-- =========================================================
UPDATE branches SET
  branchname     = 'Main Library',
  branchaddress1 = '100 University Avenue',
  branchcity     = 'Greenfield',
  branchzip      = '12345',
  branchphone    = '(555) 010-0100',
  branchemail    = 'mainlib@greenfield.edu'
WHERE branchcode = 'MPL';

INSERT INTO branches
  (branchcode, branchname, branchaddress1, branchcity, branchzip,
   branchphone, branchemail, pickup_location)
VALUES
  ('SCI','Science & Engineering Library','200 Science Drive',    'Greenfield','12346','(555) 010-0200','scilib@greenfield.edu',1),
  ('LAW','Law Library',                  '300 Justice Avenue',   'Greenfield','12347','(555) 010-0300','lawlib@greenfield.edu',1),
  ('MED','Health Sciences Library',      '400 Medical Boulevard','Greenfield','12348','(555) 010-0400','medlib@greenfield.edu',1)
ON DUPLICATE KEY UPDATE branchname = VALUES(branchname);

-- =========================================================
-- SECTION 3 : PATRON CATEGORIES
-- =========================================================
-- (category S / borrower 1 were created during install)
INSERT INTO categories
  (categorycode, description, category_type, enrolmentperiod, issuelimit, reservefee, can_be_guarantee)
VALUES
  ('STUDENT','Undergraduate Student','A',12,10,0.00,0),
  ('GRAD',   'Graduate Student',     'A',12,15,0.00,0),
  ('FACULTY','Faculty / Researcher', 'A',12,25,0.00,0),
  ('EXTERN', 'External / Community', 'A',12, 5,2.00,0)
ON DUPLICATE KEY UPDATE description = VALUES(description);

UPDATE categories SET issuelimit = 30, category_type = 'S' WHERE categorycode = 'S';

-- =========================================================
-- SECTION 4 : AUTHORISED VALUES
-- =========================================================
INSERT IGNORE INTO authorised_value_categories (category_name, is_system) VALUES
  ('CCODE',  0),
  ('LOC',    0),
  ('LOST',   1),
  ('DAMAGED',1);

INSERT INTO authorised_values (category, authorised_value, lib, lib_opac) VALUES
  ('CCODE','GEN',  'General Collection',   'General Collection'),
  ('CCODE','REF',  'Reference Collection', 'Reference'),
  ('CCODE','RES',  'Course Reserve',       'Reserve'),
  ('CCODE','SCI',  'Science Collection',   'Science'),
  ('CCODE','PER',  'Periodicals',          'Periodicals'),
  ('CCODE','SPEC', 'Special Collections',  'Special Collections'),
  ('LOC',  'MAIN', 'Main Stacks',          'Main Stacks'),
  ('LOC',  'REF',  'Reference Area',       'Reference Area'),
  ('LOC',  'RES',  'Course Reserve',       'Course Reserve'),
  ('LOC',  'STACKS','Closed Stacks',       'Closed Stacks (request at desk)'),
  ('LOC',  'PROC', 'In Processing',        NULL),
  ('LOC',  'MEND', 'Mending / Repair',     NULL),
  ('LOST', '1',    'Lost',                 'Lost'),
  ('LOST', '2',    'Long Overdue (Lost)',   'Long Overdue'),
  ('LOST', '3',    'Lost and Paid For',     'Lost'),
  ('DAMAGED','1',  'Damaged',              'Damaged')
ON DUPLICATE KEY UPDATE lib = VALUES(lib);

-- =========================================================
-- SECTION 5 : CURRENCY
-- =========================================================
INSERT IGNORE INTO currency (currency, symbol, isocode, rate, active, archived)
VALUES ('USD','$','USD',1.00000,1,0);

-- =========================================================
-- SECTION 6 : BUDGET PERIODS & FUNDS
-- =========================================================
INSERT INTO aqbudgetperiods
  (budget_period_startdate, budget_period_enddate, budget_period_active,
   budget_period_description, budget_period_total)
VALUES
  ('2023-07-01','2024-06-30',0,'FY 2023-2024',250000.00),
  ('2024-07-01','2025-06-30',0,'FY 2024-2025',275000.00),
  ('2025-07-01','2026-06-30',1,'FY 2025-2026',300000.00);

SET @bp_curr = (SELECT budget_period_id FROM aqbudgetperiods
                WHERE  budget_period_description = 'FY 2025-2026' LIMIT 1);
SET @bp_prev = (SELECT budget_period_id FROM aqbudgetperiods
                WHERE  budget_period_description = 'FY 2024-2025' LIMIT 1);

INSERT INTO aqbudgets
  (budget_code, budget_name, budget_amount, budget_period_id, budget_permission)
VALUES
  ('LIB-GEN', 'General Library Materials', 80000.00, @bp_curr, 0),
  ('LIB-SCI', 'Science & Technology',      60000.00, @bp_curr, 0),
  ('LIB-HUM', 'Humanities',                40000.00, @bp_curr, 0),
  ('LIB-SOC', 'Social Sciences',           35000.00, @bp_curr, 0),
  ('LIB-MED', 'Medical & Health Sciences', 45000.00, @bp_curr, 0),
  ('LIB-LAW', 'Law',                       25000.00, @bp_curr, 0),
  ('LIB-PER', 'Periodicals & Serials',     15000.00, @bp_curr, 0),
  ('LIB-GEN2','General Library Materials', 75000.00, @bp_prev, 0),
  ('LIB-SCI2','Science & Technology',      55000.00, @bp_prev, 0);

-- =========================================================
-- SECTION 7 : VENDORS
-- =========================================================
INSERT INTO aqbooksellers
  (name, address1, address2, phone, accountnumber, type, active,
   listprice, invoiceprice, discount, tax_rate, url)
VALUES
  ('Academic Book Distributors', '500 Publisher Row, Ste 100','New York, NY 10001',        '(212) 555-0201','ABD-2024','VENDOR',1,'USD','USD',0.1500,0.0000,'https://acadbookdist.example.com'),
  ('University Press Direct',    '600 Campus Way',           'Boston, MA 02101',           '(617) 555-0202','UPD-2024','VENDOR',1,'USD','USD',0.1200,0.0000,'https://upressdirect.example.com'),
  ('Global Science Publishers',  '700 Research Blvd',        'Chicago, IL 60601',          '(312) 555-0203','GSP-2024','VENDOR',1,'USD','USD',0.1000,0.0000,'https://globalsciencepub.example.com'),
  ('National Journal Services',  '800 Serial Lane',          'Washington, DC 20001',       '(202) 555-0204','NJS-2024','VENDOR',1,'USD','USD',0.0800,0.0000,'https://natjournalserv.example.com'),
  ('Heritage Rare Books',        '900 Antiquarian Street',   'San Francisco, CA 94101',    '(415) 555-0205','HRB-2024','VENDOR',1,'USD','USD',0.0500,0.0000,'https://heritagerarebooks.example.com');

-- =========================================================
-- SECTION 8 : STORED PROCEDURES & MARC HELPER
-- =========================================================

DELIMITER $$

-- ---------------------------------------------------------
-- Helper function: build minimal valid MARC21 XML
-- ---------------------------------------------------------
CREATE FUNCTION make_marc(
  p_bn     INT,
  p_author VARCHAR(250),
  p_title  VARCHAR(400),
  p_isbn   VARCHAR(25),
  p_pub    VARCHAR(150),
  p_year   SMALLINT,
  p_subj   VARCHAR(250),
  p_pages  INT
) RETURNS LONGTEXT
DETERMINISTIC
BEGIN
  RETURN CONCAT(
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<record xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" ',
    'xsi:schemaLocation="http://www.loc.gov/MARC21/slim ',
    'http://www.loc.gov/standards/marcxml/schema/MARC21slim.xsd" ',
    'xmlns="http://www.loc.gov/MARC21/slim">',
    '<leader>00000nam a2200000 a 4500</leader>',
    '<controlfield tag="001">',p_bn,'</controlfield>',
    '<controlfield tag="003">GRNFLD</controlfield>',
    '<controlfield tag="008">',LPAD(YEAR(NOW()) MOD 100,2,'0'),
      '0101s',p_year,'    xxu           000 0 eng d</controlfield>',
    '<datafield tag="020" ind1=" " ind2=" ">',
      '<subfield code="a">',p_isbn,'</subfield>',
    '</datafield>',
    '<datafield tag="040" ind1=" " ind2=" ">',
      '<subfield code="a">GRNFLD</subfield>',
      '<subfield code="b">eng</subfield>',
      '<subfield code="e">rda</subfield>',
      '<subfield code="c">GRNFLD</subfield>',
    '</datafield>',
    '<datafield tag="100" ind1="1" ind2=" ">',
      '<subfield code="a">',p_author,'</subfield>',
      '<subfield code="e">author.</subfield>',
    '</datafield>',
    '<datafield tag="245" ind1="1" ind2="0">',
      '<subfield code="a">',p_title,' /</subfield>',
      '<subfield code="c">',p_author,'</subfield>',
    '</datafield>',
    '<datafield tag="264" ind1=" " ind2="1">',
      '<subfield code="a">New York :</subfield>',
      '<subfield code="b">',p_pub,',</subfield>',
      '<subfield code="c">',p_year,'.</subfield>',
    '</datafield>',
    '<datafield tag="300" ind1=" " ind2=" ">',
      '<subfield code="a">',p_pages,' pages ;</subfield>',
      '<subfield code="c">24 cm</subfield>',
    '</datafield>',
    '<datafield tag="336" ind1=" " ind2=" ">',
      '<subfield code="a">text</subfield>',
      '<subfield code="b">txt</subfield>',
      '<subfield code="2">rdacontent</subfield>',
    '</datafield>',
    '<datafield tag="337" ind1=" " ind2=" ">',
      '<subfield code="a">unmediated</subfield>',
      '<subfield code="b">n</subfield>',
      '<subfield code="2">rdamedia</subfield>',
    '</datafield>',
    '<datafield tag="650" ind1=" " ind2="0">',
      '<subfield code="a">',p_subj,'.</subfield>',
    '</datafield>',
    '</record>'
  );
END$$

-- ---------------------------------------------------------
-- PROCEDURE : insert_patrons  (200 patrons)
-- Categories : STUDENT x120, GRAD x35, FACULTY x30, S x15
-- Password   : demo1234
-- ---------------------------------------------------------
CREATE PROCEDURE insert_patrons()
BEGIN
  DECLARE i      INT     DEFAULT 1;
  DECLARE v_cat  VARCHAR(10);
  DECLARE v_br   VARCHAR(10);
  DECLARE v_fn   VARCHAR(50);
  DECLARE v_ln   VARCHAR(50);
  DECLARE v_card VARCHAR(20);
  DECLARE v_uid  VARCHAR(75);
  DECLARE v_sex  CHAR(1);
  DECLARE v_dob  DATE;
  -- bcrypt hash of "demo1234"
  DECLARE v_pw   VARCHAR(60) DEFAULT '$2a$08$IXJ0l5U/ifgr1Tzey7siAO9WXQ3oAioVt/93t/5CM6QdNSSdbQSgK';

  WHILE i <= 200 DO

    SET v_cat = CASE
      WHEN i <= 120 THEN 'STUDENT'
      WHEN i <= 155 THEN 'GRAD'
      WHEN i <= 185 THEN 'FACULTY'
      ELSE 'S'
    END;

    SET v_br = ELT((i MOD 4)+1,'MPL','SCI','LAW','MED');

    SET v_fn = ELT((i MOD 40)+1,
      'James','Mary','Robert','Patricia','John','Jennifer','Michael','Linda',
      'William','Barbara','David','Elizabeth','Richard','Susan','Joseph','Jessica',
      'Thomas','Sarah','Charles','Karen','Christopher','Lisa','Daniel','Nancy',
      'Matthew','Betty','Anthony','Margaret','Mark','Sandra','Donald','Ashley',
      'Steven','Dorothy','Paul','Kimberly','Andrew','Emily','Kenneth','Donna');

    SET v_ln = ELT((i MOD 50)+1,
      'Smith','Johnson','Williams','Brown','Jones','Garcia','Miller','Davis',
      'Wilson','Taylor','Anderson','Thomas','Jackson','White','Harris','Martin',
      'Thompson','Young','Robinson','Lewis','Walker','Hall','Allen','Wright',
      'Scott','Torres','Nguyen','Hill','Flores','Green','Adams','Nelson',
      'Baker','Carter','Mitchell','Perez','Roberts','Turner','Phillips','Campbell',
      'Parker','Evans','Edwards','Collins','Stewart','Sanchez','Morris','Rogers',
      'Reed','Cook');

    SET v_sex  = IF(i MOD 2 = 0,'F','M');
    SET v_card = CONCAT('GU', LPAD(i+1000,6,'0'));
    SET v_uid  = LOWER(CONCAT(LEFT(v_fn,1), v_ln, i));

    -- DOB: ages roughly 18-60
    SET v_dob  = DATE_SUB(CURDATE(),
                   INTERVAL (18 + (i*7 MOD 42))*365 + (i MOD 365) DAY);

    INSERT INTO borrowers
      (cardnumber, surname, firstname, sex,
       address, city, state, zipcode, country,
       email, phone,
       dateofbirth, branchcode, categorycode,
       dateenrolled, dateexpiry,
       userid, password,
       privacy)
    VALUES (
      v_card, v_ln, v_fn, v_sex,
      CONCAT(100+i,' ',
        ELT((i MOD 10)+1,'Oak','Elm','Maple','Cedar','Pine',
                          'Birch','Ash','Walnut','Hickory','Cherry'),
        ' Street'),
      'Greenfield','CA',
      CONCAT('9',LPAD(i MOD 10000,4,'0')),'USA',
      CONCAT(v_uid,'@greenfield.edu'),
      CONCAT('(555) ',LPAD(i MOD 1000,3,'0'),'-',LPAD(i*7 MOD 10000,4,'0')),
      v_dob,
      v_br, v_cat,
      DATE_SUB(CURDATE(), INTERVAL (i MOD 730) DAY),
      DATE_ADD(CURDATE(), INTERVAL (365 - i MOD 300) DAY),
      v_uid, v_pw,
      1
    );

    SET i = i+1;
  END WHILE;
END$$

-- ---------------------------------------------------------
-- PROCEDURE : insert_books  (500 biblio records)
-- ---------------------------------------------------------
CREATE PROCEDURE insert_books()
BEGIN
  DECLARE i      INT     DEFAULT 1;
  DECLARE v_auth VARCHAR(250);
  DECLARE v_titl VARCHAR(400);
  DECLARE v_isbn VARCHAR(25);
  DECLARE v_pub  VARCHAR(150);
  DECLARE v_year SMALLINT;
  DECLARE v_subj VARCHAR(250);
  DECLARE v_pgs  INT;
  DECLARE v_itype VARCHAR(10);
  DECLARE v_bn   INT;

  WHILE i <= 500 DO

    -- Author  "Lastname, Firstname"
    SET v_auth = CONCAT(
      ELT((i MOD 50)+1,
        'Smith','Johnson','Williams','Brown','Jones','Garcia','Miller','Davis',
        'Wilson','Taylor','Anderson','Thomas','Jackson','White','Harris','Martin',
        'Thompson','Young','Robinson','Lewis','Walker','Hall','Allen','Wright',
        'Scott','Torres','Nguyen','Hill','Flores','Green','Adams','Nelson',
        'Baker','Carter','Mitchell','Perez','Roberts','Turner','Phillips','Campbell',
        'Parker','Evans','Edwards','Collins','Stewart','Sanchez','Morris','Rogers',
        'Reed','Cook'),
      ', ',
      ELT((i MOD 20)+1,
        'James','Mary','Robert','Patricia','John','Jennifer','Michael','Linda',
        'William','Barbara','David','Elizabeth','Richard','Susan','Joseph','Jessica',
        'Thomas','Sarah','Charles','Karen')
    );

    -- Subject
    SET v_subj = ELT((i MOD 50)+1,
      'Computer Science','Biology','Chemistry','Physics','Mathematics',
      'History','Literature','Economics','Psychology','Sociology',
      'Political Science','Philosophy','Engineering','Medicine','Law',
      'Architecture','Art History','Music Theory','Environmental Science','Astronomy',
      'Anthropology','Linguistics','Education','Business Administration','Statistics',
      'Biochemistry','Genetics','Neuroscience','Ecology','Geography',
      'Archaeology','Cultural Studies','Communication Studies','Information Science','Data Science',
      'Artificial Intelligence','Machine Learning','Quantum Physics','Organic Chemistry','Molecular Biology',
      'Public Health','Clinical Psychology','International Relations','Development Economics','Constitutional Law',
      'Medieval History','Renaissance Art','Classical Music','Contemporary Literature','Digital Humanities');

    -- Title
    SET v_titl = CONCAT(
      ELT((i MOD 15)+1,
        'Introduction to','Advanced','Principles of','Foundations of',
        'Modern','Applied','The Handbook of','Critical Perspectives on',
        'Research Methods in','Contemporary Issues in','Theory and Practice of',
        'New Approaches to','Understanding','The Complete Guide to','Innovations in'),
      ' ', v_subj,
      IF(i MOD 7 = 0,
        CONCAT(': ',
          ELT((i MOD 6)+1,
            'A Comprehensive Study','Theory and Practice',
            'Historical Perspectives','Modern Applications',
            'Research Methods','An Academic Overview')),
        '')
    );

    -- Publisher
    SET v_pub = ELT((i MOD 20)+1,
      'Oxford University Press','Cambridge University Press','MIT Press',
      'Princeton University Press','Harvard University Press','Yale University Press',
      'Stanford University Press','University of Chicago Press','Routledge','Springer',
      'Wiley','Elsevier','SAGE Publications','Pearson','McGraw-Hill',
      'W. W. Norton','Academic Press','Johns Hopkins University Press',
      'Cornell University Press','Duke University Press');

    SET v_year  = 2010 + (i MOD 15);
    SET v_pgs   = 150  + (i*17 MOD 650);

    -- Fake but plausible ISBN-13
    SET v_isbn  = CONCAT('978',
                    LPAD((i MOD 10),1,'0'),
                    LPAD(1000000+i,7,'0'),
                    LPAD(i MOD 10,1,'0'));

    SET v_itype = CASE
      WHEN i MOD 20 = 0 THEN 'THESIS'
      WHEN i MOD 15 = 0 THEN 'REF'
      ELSE 'BK'
    END;

    -- biblio
    INSERT INTO biblio
      (frameworkcode, author, title, copyrightdate, datecreated, abstract)
    VALUES (
      '',
      v_auth, v_titl, v_year,
      DATE_SUB(CURDATE(), INTERVAL (500-i+(i MOD 90)) DAY),
      CONCAT('A scholarly work on ', v_subj,
             ' intended for advanced undergraduate and graduate study.')
    );
    SET v_bn = LAST_INSERT_ID();

    -- biblioitems
    INSERT INTO biblioitems
      (biblionumber, itemtype, isbn, publicationyear, publishercode,
       pages, cn_source, cn_class)
    VALUES (
      v_bn, v_itype, v_isbn, v_year, v_pub,
      CONCAT(v_pgs,' p.'),
      'ddc',
      LPAD(FLOOR(1+(i MOD 999)),3,'0')
    );

    -- MARC XML
    INSERT INTO biblio_metadata (biblionumber, format, `schema`, metadata)
    VALUES (v_bn, 'marcxml', 'MARC21',
            make_marc(v_bn,v_auth,v_titl,v_isbn,v_pub,v_year,v_subj,v_pgs));

    SET i = i+1;
  END WHILE;
END$$

-- ---------------------------------------------------------
-- PROCEDURE : insert_items  (~1 000 items via cursor)
-- ---------------------------------------------------------
CREATE PROCEDURE insert_items()
BEGIN
  DECLARE done    INT DEFAULT FALSE;
  DECLARE v_bn    INT;
  DECLARE v_bi    INT;
  DECLARE v_itype VARCHAR(10);
  DECLARE v_idx   INT DEFAULT 0;
  DECLARE v_total INT DEFAULT 0;
  DECLARE v_copies INT;
  DECLARE v_branch VARCHAR(10);
  DECLARE v_loc   VARCHAR(80);
  DECLARE v_ccode VARCHAR(80);
  DECLARE v_price DECIMAL(8,2);
  DECLARE j       INT;

  DECLARE cur CURSOR FOR
    SELECT bi.biblionumber, bi.biblioitemnumber, bi.itemtype
    FROM   biblio b
    JOIN   biblioitems bi USING (biblionumber)
    ORDER  BY bi.biblionumber;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

  OPEN cur;
  book_loop: LOOP
    FETCH cur INTO v_bn, v_bi, v_itype;
    IF done THEN LEAVE book_loop; END IF;

    SET v_idx    = v_idx + 1;
    SET v_copies = CASE
      WHEN v_idx MOD 5 = 0 THEN 3
      WHEN v_idx MOD 3 = 0 THEN 2
      ELSE 1
    END;

    SET v_branch = ELT((v_idx MOD 4)+1,'MPL','SCI','LAW','MED');

    SET v_loc = CASE
      WHEN v_itype = 'REF'    THEN 'REF'
      WHEN v_itype = 'THESIS' THEN 'STACKS'
      WHEN v_idx MOD 8 = 0    THEN 'RES'
      ELSE 'MAIN'
    END;

    SET v_ccode = CASE
      WHEN v_itype = 'REF'    THEN 'REF'
      WHEN v_itype = 'THESIS' THEN 'SPEC'
      WHEN v_branch = 'SCI'   THEN 'SCI'
      WHEN v_idx MOD 8 = 0    THEN 'RES'
      ELSE 'GEN'
    END;

    SET v_price = ROUND(20.00 + (v_idx*3 MOD 80), 2);

    SET j = 1;
    WHILE j <= v_copies DO
      INSERT INTO items
        (biblionumber, biblioitemnumber,
         barcode, dateaccessioned,
         homebranch, holdingbranch,
         location, permanent_location,
         ccode, itype,
         price, replacementprice,
         notforloan, damaged, itemlost, withdrawn,
         datelastseen,
         itemcallnumber,
         issues, renewals)
      VALUES (
        v_bn, v_bi,
        CONCAT('GU', LPAD(v_total+j+10000,7,'0')),
        DATE_SUB(CURDATE(), INTERVAL (400-v_idx+(j*10)) DAY),
        v_branch, v_branch,
        v_loc, v_loc,
        v_ccode, v_itype,
        v_price, ROUND(v_price*1.2,2),
        IF(v_itype IN ('REF','THESIS'),1,0),
        0, 0, 0,
        DATE_SUB(NOW(), INTERVAL (v_idx MOD 120) DAY),
        CONCAT(LPAD(FLOOR(1+(v_idx MOD 999)),3,'0'),' ',
               LEFT(v_ccode,3), LPAD(j,2,'0')),
        0, 0
      );
      SET j = j+1;
    END WHILE;

    SET v_total = v_total + v_copies;
  END LOOP;
  CLOSE cur;
END$$

-- ---------------------------------------------------------
-- PROCEDURE : insert_circulation
--   300 historical returns (old_issues)
--   100 active loans  (issues)  – ~20 overdue
--    30 hold requests (reserves)
-- ---------------------------------------------------------
CREATE PROCEDURE insert_circulation()
BEGIN
  DECLARE i           INT DEFAULT 1;
  DECLARE v_bor       INT;
  DECLARE v_item      INT;
  DECLARE v_br        VARCHAR(10);
  DECLARE v_issued    DATE;
  DECLARE v_due       DATE;
  DECLARE v_returned  DATE;
  DECLARE v_renew     TINYINT;
  DECLARE max_bor     INT;
  DECLARE max_item    INT;
  DECLARE v_biblio    INT;
  DECLARE v_lim_off   INT;

  SELECT MAX(borrowernumber) INTO max_bor  FROM borrowers;
  SELECT MAX(itemnumber)     INTO max_item FROM items;

  -- ---- 300 historical checkouts ----
  SET i = 1;
  WHILE i <= 300 DO
    SET v_bor    = 2 + (i*13  MOD (max_bor  - 1));
    SET v_item   = 1 + (i*17  MOD  max_item);
    SET v_br     = ELT((i MOD 4)+1,'MPL','SCI','LAW','MED');
    SET v_renew  = i MOD 4;
    SET v_issued = DATE_SUB(CURDATE(), INTERVAL 10+(i*3 MOD 360) DAY);
    SET v_due    = DATE_ADD(v_issued,  INTERVAL 21              DAY);
    SET v_returned = DATE_ADD(v_due,   INTERVAL (-7+(i MOD 14)) DAY);

    INSERT IGNORE INTO old_issues
      (borrowernumber, itemnumber,
       date_due, issuedate, returndate,
       renewals_count, branchcode, lastreneweddate)
    VALUES (
      v_bor, v_item,
      CONCAT(v_due,      ' 23:59:00'),
      CONCAT(v_issued,   ' 09:00:00'),
      CONCAT(v_returned, ' 14:00:00'),
      v_renew, v_br,
      IF(v_renew>0, CONCAT(DATE_ADD(v_issued, INTERVAL 18 DAY),' 10:00:00'), NULL)
    );

    UPDATE items SET
      issues           = COALESCE(issues,0) + 1,
      datelastborrowed = v_issued,
      datelastseen     = CONCAT(v_returned,' 14:00:00')
    WHERE itemnumber = v_item;

    -- Statistics
    INSERT INTO statistics
      (datetime, branch, value, type, other,
       itemnumber, itemtype, location,
       borrowernumber, categorycode, interface)
    SELECT
      CONCAT(v_issued,' 09:00:00'),
      v_br, 0, 'issue', '',
      v_item, itype, location,
      v_bor,
      (SELECT categorycode FROM borrowers WHERE borrowernumber=v_bor LIMIT 1),
      'intranet'
    FROM items WHERE itemnumber = v_item;

    SET i = i+1;
  END WHILE;

  -- ---- 100 active checkouts ----
  SET i = 1;
  SET @item_cursor = 1;

  WHILE i <= 100 DO
    SET v_bor = 2 + (i*11 MOD (max_bor - 1));
    SET v_br  = ELT((i MOD 4)+1,'MPL','SCI','LAW','MED');

    -- Pick an item not already on loan
    SELECT itemnumber INTO v_item
    FROM   items
    WHERE  notforloan = 0
      AND  withdrawn  = 0
      AND  itemlost   = 0
      AND  onloan IS  NULL
      AND  itemnumber NOT IN (SELECT itemnumber FROM issues)
    LIMIT  1;

    IF v_item IS NOT NULL THEN
      SET v_renew  = i MOD 3;
      SET v_issued = DATE_SUB(CURDATE(), INTERVAL 1+(i MOD 28) DAY);
      -- Every 5th loan is overdue
      SET v_due = IF(i MOD 5 = 0,
                     DATE_SUB(CURDATE(), INTERVAL 1+(i MOD 10) DAY),
                     DATE_ADD(v_issued,  INTERVAL 21            DAY));

      INSERT IGNORE INTO issues
        (borrowernumber, itemnumber,
         date_due, issuedate,
         renewals_count, branchcode, lastreneweddate)
      VALUES (
        v_bor, v_item,
        CONCAT(v_due,    ' 23:59:00'),
        CONCAT(v_issued, ' 09:00:00'),
        v_renew, v_br,
        IF(v_renew>0,
           CONCAT(DATE_ADD(v_issued, INTERVAL 18 DAY),' 10:00:00'),
           NULL)
      );

      UPDATE items SET
        onloan           = v_due,
        datelastborrowed = v_issued,
        issues           = COALESCE(issues,0)+1
      WHERE itemnumber = v_item;

      SET v_item = NULL;
    END IF;

    SET i = i+1;
  END WHILE;

  -- ---- 30 holds ----
  SET i = 1;
  WHILE i <= 30 DO
    SET v_bor = 2 + (i*7 MOD (max_bor - 1));
    SET v_br  = ELT((i MOD 4)+1,'MPL','SCI','LAW','MED');

    SET v_lim_off = i MOD 50;
    SELECT biblionumber INTO v_biblio
    FROM   biblio
    ORDER  BY biblionumber
    LIMIT  1 OFFSET v_lim_off;

    INSERT IGNORE INTO reserves
      (borrowernumber, reservedate, biblionumber,
       branchcode, priority, found, expirationdate)
    VALUES (
      v_bor,
      DATE_SUB(CURDATE(), INTERVAL (i MOD 14) DAY),
      v_biblio,
      v_br,
      (i MOD 5)+1,
      IF(i MOD 5=0,'W',NULL),
      DATE_ADD(CURDATE(), INTERVAL 30 DAY)
    );

    SET i = i+1;
  END WHILE;
END$$

-- ---------------------------------------------------------
-- PROCEDURE : insert_acquisitions
--   15 baskets, 10 invoices, 75 orders
-- ---------------------------------------------------------
CREATE PROCEDURE insert_acquisitions()
BEGIN
  DECLARE i          INT DEFAULT 1;
  DECLARE v_seller   INT;
  DECLARE v_basketno INT;
  DECLARE v_invid    INT;
  DECLARE v_budget   INT;
  DECLARE v_biblio   INT;
  DECLARE v_qty      SMALLINT;
  DECLARE v_price    DECIMAL(13,2);
  DECLARE max_biblio INT;
  DECLARE v_lim_bas  INT;
  DECLARE v_lim_bud  INT;

  SELECT MAX(biblionumber) INTO max_biblio FROM biblio;

  -- 15 baskets (3 per vendor)
  SET i = 1;
  WHILE i <= 15 DO
    SET v_seller = ((i-1) MOD 5)+1;

    INSERT INTO aqbasket
      (basketname, note, creationdate, closedate,
       booksellerid, authorisedby, branch, create_items)
    VALUES (
      CONCAT('Basket-2025-', LPAD(i,3,'0'),' – ',
        ELT(v_seller,
          'Academic Book Dist.','University Press Direct',
          'Global Science Pub.','National Journal Svc','Heritage Rare Books')),
      CONCAT('FY 2025-2026 acquisition batch #',i),
      DATE_SUB(CURDATE(), INTERVAL (120-i*7) DAY),
      IF(i<=10, DATE_SUB(CURDATE(), INTERVAL (55-i*4) DAY), NULL),
      v_seller,
      'koha',
      ELT((i MOD 4)+1,'MPL','SCI','LAW','MED'),
      'ordering'
    );
    SET v_basketno = LAST_INSERT_ID();

    -- Invoice for each of the first 10 (closed) baskets
    IF i <= 10 THEN
      INSERT INTO aqinvoices
        (invoicenumber, booksellerid, shipmentdate, billingdate,
         closedate, shipmentcost)
      VALUES (
        CONCAT('INV-2025-', LPAD(i,4,'0')),
        v_seller,
        DATE_SUB(CURDATE(), INTERVAL (45-i*4) DAY),
        DATE_SUB(CURDATE(), INTERVAL (40-i*4) DAY),
        DATE_SUB(CURDATE(), INTERVAL (25-i*2) DAY),
        ROUND(15+(i*7 MOD 35),2)
      );
    END IF;

    SET i = i+1;
  END WHILE;

  -- 75 orders distributed across baskets
  SET i = 1;
  WHILE i <= 75 DO
    SET v_biblio = 1 + (i*11 MOD max_biblio);

    SET v_lim_bas = i MOD 15;
    SET v_lim_bud = i MOD 7;
    SELECT basketno  INTO v_basketno FROM aqbasket
      ORDER BY basketno  LIMIT 1 OFFSET v_lim_bas;
    SELECT budget_id INTO v_budget   FROM aqbudgets
      WHERE budget_period_id = @bp_curr
      ORDER BY budget_id LIMIT 1 OFFSET v_lim_bud;

    SET v_qty   = CASE WHEN i MOD 5=0 THEN 3 WHEN i MOD 3=0 THEN 2 ELSE 1 END;
    SET v_price = ROUND(25+(i*11 MOD 75),2);

    -- Find matching invoice for this basket's vendor
    SELECT inv.invoiceid INTO v_invid
    FROM   aqinvoices inv
    JOIN   aqbasket   bas ON bas.booksellerid = inv.booksellerid
    WHERE  bas.basketno = v_basketno
    LIMIT  1;

    INSERT INTO aqorders
      (biblionumber, basketno, entrydate,
       quantity, quantityreceived,
       listprice, unitprice, rrp, ecost,
       discount, currency,
       budget_id, invoiceid, datereceived,
       orderstatus)
    VALUES (
      v_biblio, v_basketno,
      DATE_SUB(CURDATE(), INTERVAL (100-i) DAY),
      v_qty,
      IF(i<=60, v_qty, 0),
      v_price, ROUND(v_price*0.88,2), v_price, ROUND(v_price*0.88,2),
      0.1200,'USD',
      v_budget,
      IF(i<=60, v_invid,  NULL),
      IF(i<=60, DATE_SUB(CURDATE(), INTERVAL (35-i MOD 30) DAY), NULL),
      IF(i<=60,'complete', IF(i<=70,'ordered','new'))
    );

    SET i = i+1;
  END WHILE;
END$$

-- ---------------------------------------------------------
-- PROCEDURE : insert_serials
--   10 journal subscriptions, 12 issues each
-- ---------------------------------------------------------
CREATE PROCEDURE insert_serials()
BEGIN
  DECLARE i      INT DEFAULT 1;
  DECLARE j      INT;
  DECLARE v_bn   INT;
  DECLARE v_subid INT;
  DECLARE v_freq  INT;
  DECLARE v_npat  INT;
  DECLARE v_budid INT;

  -- Subscription frequencies
  INSERT INTO subscription_frequencies
    (description, displayorder, unit, unitsperissue, issuesperunit)
  VALUES
    ('Monthly',   1,'month',1,1),
    ('Quarterly', 2,'month',3,1),
    ('Weekly',    3,'week', 1,1),
    ('Annual',    4,'year', 1,1),
    ('Bi-monthly',5,'month',2,1)
  ON DUPLICATE KEY UPDATE description=VALUES(description);

  -- Number pattern  Vol X No Y
  INSERT INTO subscription_numberpatterns
    (label, displayorder, description, numberingmethod,
     label1,add1,every1,whenmorethan1,setto1,numbering1,
     label2,add2,every2,whenmorethan2,setto2,numbering2)
  VALUES
    ('Vol/No',1,'Volume and Number','Vol.{X} No.{Y}',
     'Volume',1,1,99,1,'continuous',
     'Number',1,1,12,1,'restart')
  ON DUPLICATE KEY UPDATE label=label;

  SET v_freq  = (SELECT id FROM subscription_frequencies  WHERE description='Monthly'  LIMIT 1);
  SET v_npat  = (SELECT id FROM subscription_numberpatterns WHERE label='Vol/No'       LIMIT 1);
  SET v_budid = (SELECT budget_id FROM aqbudgets WHERE budget_code='LIB-PER'           LIMIT 1);

  WHILE i <= 10 DO

    -- Biblio for the journal
    INSERT INTO biblio (frameworkcode, author, title, copyrightdate, datecreated, serial)
    VALUES (
      'SER','',
      ELT(i,
        'Journal of Computer Science Research',
        'Annual Review of Biology',
        'Physics Letters International',
        'Mathematical Annals',
        'Historical Studies Quarterly',
        'Economic Theory and Policy',
        'Journal of Clinical Medicine',
        'Environmental Science & Technology',
        'Law Review International',
        'Social Sciences Annual'),
      YEAR(CURDATE()),
      DATE_SUB(CURDATE(), INTERVAL i*90 DAY),
      1
    );
    SET v_bn = LAST_INSERT_ID();

    INSERT INTO biblioitems (biblionumber, itemtype, issn, publicationyear, publishercode)
    VALUES (
      v_bn,'JNL',
      CONCAT(LPAD(i*111,4,'0'),'-',LPAD(i*222 MOD 10000,4,'0')),
      YEAR(CURDATE()),
      ELT((i MOD 5)+1,'Academic Press','Springer','Elsevier','Wiley','SAGE Publications')
    );

    INSERT INTO biblio_metadata (biblionumber, format, `schema`, metadata)
    VALUES (v_bn,'marcxml','MARC21', CONCAT(
      '<?xml version="1.0" encoding="UTF-8"?>',
      '<record xmlns="http://www.loc.gov/MARC21/slim">',
      '<leader>00000nas a2200000 a 4500</leader>',
      '<controlfield tag="008">',LPAD(YEAR(NOW()) MOD 100,2,'0'),
        '0101d',YEAR(CURDATE()),'9999xxumr p       0   a0eng d</controlfield>',
      '<datafield tag="022" ind1=" " ind2=" ">',
        '<subfield code="a">',LPAD(i*111,4,'0'),'-',LPAD(i*222 MOD 10000,4,'0'),'</subfield>',
      '</datafield>',
      '<datafield tag="245" ind1="0" ind2="0">',
        '<subfield code="a">',
          ELT(i,
            'Journal of Computer Science Research',
            'Annual Review of Biology',
            'Physics Letters International',
            'Mathematical Annals',
            'Historical Studies Quarterly',
            'Economic Theory and Policy',
            'Journal of Clinical Medicine',
            'Environmental Science & Technology',
            'Law Review International',
            'Social Sciences Annual'),
        '</subfield>',
      '</datafield>',
      '</record>'
    ));

    -- Subscription
    INSERT INTO subscription
      (biblionumber, librarian, startdate,
       aqbooksellerid, cost, aqbudgetid,
       periodicity, countissuesperunit,
       notes, status,
       firstacquidate, branchcode,
       numberpattern,
       lastvalue1, innerloop1,
       lastvalue2, innerloop2,
       weeklength, monthlength)
    VALUES (
      v_bn,'koha',
      DATE_SUB(CURDATE(), INTERVAL 12 MONTH),
      4,                                           -- NJS vendor id = 4
      ROUND(500+(i*150),2),
      v_budid,
      v_freq, 1,
      CONCAT('Annual subscription – vol.',i,' on order'),
      '1',
      DATE_SUB(CURDATE(), INTERVAL 12 MONTH),
      ELT((i MOD 4)+1,'MPL','SCI','LAW','MED'),
      v_npat,
      1, 0,
      (MONTH(CURDATE())-1), 0,
      0, 12
    );
    SET v_subid = LAST_INSERT_ID();

    INSERT INTO subscriptionhistory
      (biblionumber, subscriptionid,
       histstartdate, missinglist, recievedlist, opacnote, librariannote)
    VALUES
      (v_bn, v_subid,
       DATE_SUB(CURDATE(), INTERVAL 12 MONTH),
       '', '', '', '');

    -- 12 serial issues (11 arrived + 1 expected)
    SET j = 1;
    WHILE j <= 12 DO
      INSERT INTO serial
        (biblionumber, subscriptionid,
         serialseq, serialseq_x, serialseq_y,
         status, planneddate, publisheddate)
      VALUES (
        v_bn, v_subid,
        CONCAT('Vol.',i,' No.',j),
        i, j,
        IF(j<12, 2, IF(j=12, 1, 3)),
        DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 12 MONTH), INTERVAL j MONTH),
        IF(j<12,
           DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 12 MONTH), INTERVAL j MONTH),
           NULL)
      );
      SET j = j+1;
    END WHILE;

    SET i = i+1;
  END WHILE;
END$$

DELIMITER ;

-- =========================================================
-- SECTION 9 : EXECUTE ALL PROCEDURES
-- =========================================================
SELECT 'Starting patron import...'  AS status;
CALL insert_patrons();
SELECT CONCAT('Patrons inserted: ', COUNT(*)-1) AS status FROM borrowers;

SELECT 'Starting book import...'    AS status;
CALL insert_books();
SELECT CONCAT('Books inserted: ',   COUNT(*)) AS status FROM biblio WHERE serial IS NULL OR serial = 0;

SELECT 'Starting item import...'    AS status;
CALL insert_items();
SELECT CONCAT('Items inserted: ',   COUNT(*)) AS status FROM items;

SELECT 'Starting circulation...'    AS status;
CALL insert_circulation();
SELECT CONCAT('Active loans: ',     COUNT(*)) AS status FROM issues;
SELECT CONCAT('Loan history: ',     COUNT(*)) AS status FROM old_issues;
SELECT CONCAT('Holds: ',            COUNT(*)) AS status FROM reserves;

SELECT 'Starting acquisitions...'  AS status;
CALL insert_acquisitions();
SELECT CONCAT('Baskets: ',          COUNT(*)) AS status FROM aqbasket;
SELECT CONCAT('Orders: ',           COUNT(*)) AS status FROM aqorders;
SELECT CONCAT('Invoices: ',         COUNT(*)) AS status FROM aqinvoices;

SELECT 'Starting serials...'        AS status;
CALL insert_serials();
SELECT CONCAT('Subscriptions: ',    COUNT(*)) AS status FROM subscription;
SELECT CONCAT('Serial issues: ',    COUNT(*)) AS status FROM serial;

-- =========================================================
-- SECTION 10 : CLEANUP
-- =========================================================
DROP FUNCTION  IF EXISTS make_marc;
DROP PROCEDURE IF EXISTS insert_patrons;
DROP PROCEDURE IF EXISTS insert_books;
DROP PROCEDURE IF EXISTS insert_items;
DROP PROCEDURE IF EXISTS insert_circulation;
DROP PROCEDURE IF EXISTS insert_acquisitions;
DROP PROCEDURE IF EXISTS insert_serials;

SET FOREIGN_KEY_CHECKS = 1;

-- =========================================================
-- SECTION 11 : VERIFICATION SUMMARY
-- =========================================================
SELECT '' AS '';
SELECT '==============================' AS '';
SELECT '  GREENFIELD UNIVERSITY DEMO  ' AS '';
SELECT '==============================' AS '';
SELECT CONCAT('  Patron accounts  : ', COUNT(*)-1)        AS '' FROM borrowers;
SELECT CONCAT('  Book titles      : ', COUNT(*))           AS '' FROM biblio WHERE serial=0 OR serial IS NULL;
SELECT CONCAT('  Journal titles   : ', COUNT(*))           AS '' FROM biblio WHERE serial=1;
SELECT CONCAT('  Physical items   : ', COUNT(*))           AS '' FROM items;
SELECT CONCAT('  Active loans     : ', COUNT(*))           AS '' FROM issues;
SELECT CONCAT('  Overdue loans    : ', COUNT(*))           AS '' FROM issues WHERE date_due < NOW();
SELECT CONCAT('  Loan history     : ', COUNT(*))           AS '' FROM old_issues;
SELECT CONCAT('  Holds queued     : ', COUNT(*))           AS '' FROM reserves;
SELECT CONCAT('  Vendors          : ', COUNT(*))           AS '' FROM aqbooksellers;
SELECT CONCAT('  Purchase orders  : ', COUNT(*))           AS '' FROM aqorders;
SELECT CONCAT('  Invoices         : ', COUNT(*))           AS '' FROM aqinvoices;
SELECT CONCAT('  Subscriptions    : ', COUNT(*))           AS '' FROM subscription;
SELECT CONCAT('  Serial issues    : ', COUNT(*))           AS '' FROM serial;
SELECT CONCAT('  Statistics rows  : ', COUNT(*))           AS '' FROM statistics;
SELECT '==============================' AS '';
SELECT '  Login: koha / koha (admin)  ' AS '';
SELECT '  Patron login: use userid    ' AS '';
SELECT '  Patron password: demo1234   ' AS '';
SELECT '==============================' AS '';
