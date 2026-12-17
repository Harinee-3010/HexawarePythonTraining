
CREATE DATABASE IF NOT EXISTS CrimeManagement;
USE CrimeManagement;

CREATE TABLE Crime (
    CrimeID INT PRIMARY KEY,
    CaseID INT,
    IncidentType VARCHAR(255),
    IncidentDate DATE,
    Location VARCHAR(255),
    Description TEXT,
    Status VARCHAR(30)
);

CREATE TABLE Victim (
    VictimID INT PRIMARY KEY,
    CrimeID INT,
    Name VARCHAR(255),
    Age INT,
    ContactInfo VARCHAR(255),
    Injuries VARCHAR(255),
    FOREIGN KEY (CrimeID) REFERENCES Crime(CrimeID)
);

CREATE TABLE Suspect (
    SuspectID INT PRIMARY KEY,
    CrimeID INT,
    Name VARCHAR(255),
    Age INT,
    Description TEXT,
    CriminalHistory TEXT,
    FOREIGN KEY (CrimeID) REFERENCES Crime(CrimeID)
);



INSERT INTO Crime
(CrimeID, CaseID, IncidentType, IncidentDate, Location, Description, Status)
VALUES
(1, 100, 'Robbery', '2023-09-15', '123 Main St, Cityville', 'Armed robbery at a convenience store', 'Open'),
(2, 100, 'Homicide', '2023-09-20', '456 Elm St, Townsville', 'Investigation into a murder case', 'Under Investigation'),
(3, 200, 'Theft', '2023-09-10', '789 Oak St, Villagetown', 'Shoplifting incident at a mall', 'Closed'),
(4, 300, 'Assault', '2023-09-25', '101 Park St, Cityville', 'Physical assault incident', 'Open');

INSERT INTO Victim
(VictimID, CrimeID, Name, Age, ContactInfo, Injuries)
VALUES
(1, 1, 'John Doe', 28, 'johndoe@example.com', 'Minor injuries'),
(2, 2, 'Jane Smith', 35, 'janesmith@example.com', 'Deceased'),
(3, 3, 'Alice Johnson', 30, 'alicejohnson@example.com', 'None'),
(4, 4, 'David Brown', 25, 'david@example.com', 'Major injuries');

INSERT INTO Suspect
(SuspectID, CrimeID, Name, Age, Description, CriminalHistory)
VALUES
(1, 1, 'Robber 1', 32, 'Armed and masked robber', 'Previous robbery convictions'),
(2, 2, 'Unknown', NULL, 'Investigation ongoing', NULL),
(3, 3, 'Suspect 1', 25, 'Shoplifting suspect', 'Prior shoplifting arrests'),
(4, 4, 'Robber 1', 40, 'Assault suspect', 'Previous assault records');

-- q1
SELECT *
FROM Crime
WHERE Status = 'Open';


-- Q2
SELECT COUNT(*) AS Total_Incidents
FROM Crime;

-- Q3
SELECT DISTINCT IncidentType
FROM Crime;

-- Q4
SELECT *
FROM Crime
WHERE IncidentDate BETWEEN '2023-09-01' AND '2023-09-10';

-- Q5
SELECT Name, Age
FROM (
    SELECT Name, Age FROM Victim
    UNION ALL
    SELECT Name, Age FROM Suspect
) AS Persons
ORDER BY Age DESC;


-- Q6
SELECT AVG(Age) AS Average_Age
FROM (
    SELECT Age FROM Victim
    UNION ALL
    SELECT Age FROM Suspect
) AS Persons;


-- Q7
SELECT IncidentType, COUNT(*) AS Total
FROM Crime
WHERE Status = 'Open'
GROUP BY IncidentType;


-- Q8
SELECT Name
FROM Victim
WHERE Name LIKE '%Doe%'
UNION
SELECT Name
FROM Suspect
WHERE Name LIKE '%Doe%';


-- Q9
SELECT v.Name, c.Status
FROM Victim v
JOIN Crime c ON v.CrimeID = c.CrimeID
WHERE c.Status IN ('Open', 'Closed')
UNION
SELECT s.Name, c.Status
FROM Suspect s
JOIN Crime c ON s.CrimeID = c.CrimeID
WHERE c.Status IN ('Open', 'Closed');


-- Q10
SELECT DISTINCT c.IncidentType
FROM Crime c
JOIN Victim v ON c.CrimeID = v.CrimeID
WHERE v.Age IN (30, 35)
UNION
SELECT DISTINCT c.IncidentType
FROM Crime c
JOIN Suspect s ON c.CrimeID = s.CrimeID
WHERE s.Age IN (30, 35);


-- Q11
SELECT Name
FROM Victim
WHERE CrimeID IN (
    SELECT CrimeID
    FROM Crime
    WHERE IncidentType = 'Robbery'
)
UNION
SELECT Name
FROM Suspect
WHERE CrimeID IN (
    SELECT CrimeID
    FROM Crime
    WHERE IncidentType = 'Robbery'
);


-- Q12
SELECT IncidentType, COUNT(*) AS Total
FROM Crime
WHERE Status = 'Open'
GROUP BY IncidentType
HAVING COUNT(*) > 1;

-- Q13
SELECT DISTINCT c.*
FROM Crime c
JOIN Suspect s ON c.CrimeID = s.CrimeID
JOIN Victim v ON s.Name = v.Name
WHERE s.CrimeID <> v.CrimeID;


-- Q14
SELECT
    c.CrimeID,
    c.IncidentType,
    c.Status,
    v.Name AS VictimName,
    v.Age AS VictimAge,
    s.Name AS SuspectName,
    s.Age AS SuspectAge
FROM Crime c
LEFT JOIN Victim v ON c.CrimeID = v.CrimeID
LEFT JOIN Suspect s ON c.CrimeID = s.CrimeID;


-- Q15
SELECT DISTINCT c.*
FROM Crime c
JOIN Suspect s ON c.CrimeID = s.CrimeID
WHERE s.Age > ANY (
    SELECT v.Age
    FROM Victim v
    WHERE v.CrimeID = c.CrimeID
);


-- Q16
SELECT Name, COUNT(DISTINCT CrimeID) AS Total_Incidents
FROM Suspect
GROUP BY Name
HAVING COUNT(DISTINCT CrimeID) > 1;


-- Q17
SELECT c.*
FROM Crime c
LEFT JOIN Suspect s ON c.CrimeID = s.CrimeID
WHERE s.SuspectID IS NULL;


-- Q18
SELECT
    CaseID,
    GROUP_CONCAT(IncidentType) AS IncidentTypes
FROM Crime
GROUP BY CaseID
HAVING
    SUM(CASE WHEN IncidentType = 'Homicide' THEN 1 ELSE 0 END) >= 1
    AND
    SUM(CASE WHEN IncidentType NOT IN ('Homicide', 'Robbery') THEN 1 ELSE 0 END) = 0;


-- Q19
SELECT
    c.CrimeID,
    c.IncidentType,
    COALESCE(s.Name, 'No Suspect') AS SuspectName
FROM Crime c
LEFT JOIN Suspect s ON c.CrimeID = s.CrimeID;


-- Q20
SELECT s.*
FROM Suspect s
JOIN Crime c ON s.CrimeID = c.CrimeID
WHERE c.IncidentType IN ('Robbery', 'Assault');
