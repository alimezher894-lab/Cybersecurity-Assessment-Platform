-- 1. مسح أي قاعدة بيانات قديمة لمنع التداخل والبدء من جديد
DROP DATABASE IF EXISTS compliance_db;

-- 2. إنشاء قاعدة البيانات الجديدة واستخدامها
CREATE DATABASE compliance_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE compliance_db;

-- 3. إنشاء الجداول
CREATE TABLE Organizations (
    OrgID INT PRIMARY KEY AUTO_INCREMENT,
    OrgName VARCHAR(255) NOT NULL,
    Industry VARCHAR(100),
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Users (
    UserID INT PRIMARY KEY AUTO_INCREMENT,
    Username VARCHAR(100) NOT NULL,
    Role VARCHAR(50),
    OrgID INT,
    FOREIGN KEY (OrgID) REFERENCES Organizations(OrgID)
);

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(255) NOT NULL,
    Description TEXT
);

CREATE TABLE Questions (
    QuestionID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryID INT,
    QuestionText TEXT NOT NULL,
    RiskWeight INT CHECK (RiskWeight BETWEEN 1 AND 5),
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE Assessments (
    AssessmentID INT PRIMARY KEY AUTO_INCREMENT,
    OrgID INT,
    ConductedBy INT,
    AssessmentDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    TotalRiskScore DECIMAL(5,2),
    FOREIGN KEY (OrgID) REFERENCES Organizations(OrgID),
    FOREIGN KEY (ConductedBy) REFERENCES Users(UserID)
);

CREATE TABLE Assessment_Answers (
    AnswerID INT PRIMARY KEY AUTO_INCREMENT,
    AssessmentID INT,
    QuestionID INT,
    IsCompliant BOOLEAN NOT NULL,
    EngineerNotes TEXT,
    FOREIGN KEY (AssessmentID) REFERENCES Assessments(AssessmentID),
    FOREIGN KEY (QuestionID) REFERENCES Questions(QuestionID)
);

-- 4. إدخال البيانات الأساسية (المؤسسة والمستخدم)
INSERT INTO Organizations (OrgID, OrgName, Industry) VALUES (1, 'الشركة التقنية الحديثة', 'تكنولوجيا المعلومات');
INSERT INTO Users (UserID, Username, Role, OrgID) VALUES (1, 'مهندس الأمن السيبراني', 'Admin', 1);

-- 5. إدخال فئات التقييم
INSERT INTO Categories (CategoryID, CategoryName, Description) VALUES
(1, 'أمان الشبكات وبروتوكولات الاتصال', 'تقييم حماية الشبكة الداخلية والاتصالات الخارجية'),
(2, 'حماية أنظمة قواعد البيانات', 'تقييم سياسات أمان قواعد البيانات ومنع التسريبات'),
(3, 'أمن تطبيقات الويب', 'تقييم حماية الواجهات وتشفير البيانات أثناء النقل'),
(4, 'إدارة الوصول والهوية', 'تقييم سياسات المصادقة وصلاحيات المستخدمين');

-- 6. إدخال أسئلة الأمن السيبراني
INSERT INTO Questions (CategoryID, QuestionText, RiskWeight) VALUES
(1, 'هل تم التخلي تماماً عن معيار WPA2 القديم وترقية جميع الشبكات اللاسلكية الداخلية للعمل ببروتوكول WPA3؟', 4),
(1, 'هل يتم تطبيق بروتوكول IPsec لتأمين وتشفير جميع قنوات الاتصال عن بُعد؟', 5),
(1, 'هل يتم تطبيق مبدأ العزل الشبكي لخوادم قواعد البيانات الحساسة؟', 4),
(2, 'هل يتم استخدام الاستعلامات ذات المعلمات لمنع حقن الأكواد الخبيثة؟', 5),
(2, 'هل تخضع أوامر معالجة البيانات (DML) لسياسة أقل الامتيازات؟', 5),
(2, 'هل يتم تفعيل سجلات التدقيق لجميع استعلامات قاعدة البيانات الحساسة؟', 3),
(3, 'هل يتم تطبيق عمليات التحقق من صحة المدخلات على مستويي العميل والخادم؟', 4),
(3, 'هل يتم فرض بروتوكول HTTPS عبر جميع صفحات وتطبيقات الويب؟', 5),
(3, 'هل تم تكوين خادم الويب لإرسال ترويسات الأمان الأساسية؟', 3),
(4, 'هل تم تفعيل المصادقة متعددة العوامل (MFA) بشكل إلزامي للحسابات الإدارية؟', 5),
(4, 'هل توجد سياسة تقنية مفعلة تفرض تعقيد كلمات المرور وتغييرها دورياً؟', 3),
(4, 'هل يتم إجراء مراجعة آلية كل 3 أشهر لإلغاء صلاحيات الوصول؟', 4);