CREATE TABLE Job (
    id INT IDENTITY(1,1) PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    description VARCHAR(MAX),
    location VARCHAR(100),
    isActive BIT DEFAULT 1
);

CREATE TABLE Candidate (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    resumeLink VARCHAR(255) NOT NULL,

    jobId INT NOT NULL,
    status VARCHAR(20) DEFAULT 'APPLIED',
    appliedAt DATETIME DEFAULT GETDATE(),

    CONSTRAINT fk_candidate_job 
        FOREIGN KEY (jobId) REFERENCES Job(id),

    -- Prevent same candidate applying twice for same job
    CONSTRAINT uq_candidate_job UNIQUE (email, jobId),

    -- Status validation
    CONSTRAINT chk_status 
        CHECK (status IN ('APPLIED','SHORTLISTED','REJECTED','SELECTED'))
);

INSERT INTO Job VALUES
('Backend Developer', 'Java and SQL Developer', 'Bangalore', 1),
('Frontend Developer', 'React Developer', 'Hyderabad', 1),
('Data Analyst', 'SQL and Power BI', 'Pune', 1),
('DevOps Engineer', 'AWS and CI/CD', 'Chennai', 0),
('Full Stack Developer', 'MERN Stack', 'Delhi', 1);

INSERT INTO Candidate VALUES
('Amit Sharma', 'amit@gmail.com', 'https://resume.link/amit', 1),
('Neha Verma', 'neha@gmail.com', 'https://resume.link/neha', 2),
('Rohit Das', 'rohit@gmail.com', 'https://resume.link/rohit', 3),
('Pooja Singh', 'pooja@gmail.com', 'https://resume.link/pooja', 1),
('Karan Mehta', 'karan@gmail.com', 'https://resume.link/karan', 5);

SELECT * FROM Job
WHERE isActive = 1;

SELECT id, name, status, appliedAt
FROM Candidate
WHERE id = 1;

GO
CREATE PROCEDURE UpdateCandidateStatus
    @candidateId INT,
    @newStatus VARCHAR(20)
AS
BEGIN
    DECLARE @currentStatus VARCHAR(20);

    SELECT @currentStatus = status
    FROM Candidate
    WHERE id = @candidateId;

    IF @currentStatus IS NULL
    BEGIN
        RAISERROR('Invalid Candidate ID', 16, 1);
        RETURN;
    END

    IF (
        (@currentStatus = 'APPLIED' AND @newStatus IN ('SHORTLISTED','REJECTED'))
        OR
        (@currentStatus = 'SHORTLISTED' AND @newStatus = 'SELECTED')
       )
    BEGIN
        UPDATE Candidate
        SET status = @newStatus
        WHERE id = @candidateId;
    END
    ELSE
    BEGIN
        RAISERROR('Invalid Status Transition', 16, 1);
    END
END;
GO
EXEC UpdateCandidateStatus 1, 'SHORTLISTED';
EXEC UpdateCandidateStatus 1, 'SELECTED';
EXEC UpdateCandidateStatus 2, 'REJECTED';

