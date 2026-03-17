DELETE FROM all_publication WHERE title like 'Poster:%';
DELETE FROM all_publication WHERE title like 'POSTER:%';
DELETE FROM all_publication WHERE title like 'Demo:%';
DELETE FROM all_publication WHERE title like 'Poster Abstract:%';
DELETE FROM all_publication WHERE title like '%: poster abstract';

INSERT INTO publication (author, title, year, conferenceId)
SELECT p.author, p.title, p.year, c.id
FROM all_publication p
JOIN conference c ON LOWER(p.area) = LOWER(c.acronym)
WHERE p.country = 'kr';

INSERT INTO statistics (country, year, count, conferenceId)
SELECT p.country, p.year, 1, c.id
FROM all_publication p
JOIN conference c ON LOWER(p.area) = LOWER(c.acronym)
ON DUPLICATE KEY UPDATE count = count + 1;


-- 1. (2020, 'FIRST') 및 (2024, 'SECOND')가 rating 테이블에 없으면 추가
INSERT IGNORE INTO rating (year, grade) VALUES (2024, 'FIRST'), (2024, 'SECOND');

-- 2. @first_rating_id, @second_rating_id 변수에 해당 등급의 id 저장
SET @first_rating_id = (SELECT id FROM rating WHERE year = 2024 AND grade = 'FIRST');
SET @second_rating_id = (SELECT id FROM rating WHERE year = 2024 AND grade = 'SECOND');

INSERT INTO conference_rating (conferenceId, ratingId)
SELECT c.id, @first_rating_id
FROM conference c
WHERE c.acronym IN (
    'AAAI', 'ACL', 'CVPR', 'ECCV', 'EMNLP', 'ICML', 'NAACL', 'NeurIPS/NIPS',
    'ASPLOS', 'HPCA', 'ISCA', 'MICRO', 'ICCV', 'ICLR', 'MICCAI', 'PODC',
    'CCS', 'CRYPTO', 'EUROCRYPT', 'NDSS', 'S&P', 'USENIX Security', 'UBICOMP',
    'CONEXT', 'INFOCOM', 'MobiCom', 'MobiSys', 'SIGCOMM', 'WWW', 'WSDM',
    'OSDI', 'SOSP', 'EuroSys', 'RTAS', 'RTSS', 'USENIXATC', 'NSDI', 'SC', 'FAST',
    'CIKM', 'ICDE', 'ICDM', 'SIGMOD', 'VLDB', 'PODS', 'KDD',
    'CAV', 'FOCS', 'LICS', 'POPL', 'SODA', 'STOC', 'PACT', 'PLDI', 'PPoPP',
    'SIGSOFT', 'ICFP', 'ICSE', 'IMC', 'ISSTA', 'OOPSLA', 'SIGMETRICS', 'SoCC', 'UIST', 'VIS', 'CHI',
    'DAC', 'ISMAR', 'ISMB', 'SIGGRAPH', 'SIGGRAPH-ASIA', 'SIGIR', 'SOCG', 'VR'
)
ON DUPLICATE KEY UPDATE ratingId = @first_rating_id;

INSERT INTO conference_rating (conferenceId, ratingId)
SELECT c.id, @second_rating_id
FROM conference c
WHERE c.acronym IN (
    'AAMAS', 'ACCV', 'ACL Findings', 'AISTATS', 'BCB', 'BIBM', 'COLING', 'COLT', 'CoNLL', 'CoRL',
    'EACL', 'ECCB', 'EMNLP Findings', 'IJCAI', 'IJCNLP', 'ICASSP', 'ICRA', 'InterSpeech', 'IPMI', 'IROS',
    'CASES', 'CGO', 'DATE', 'FCCM', 'FPGA', 'FPL', 'ICCAD', 'ICCD', 'ICCPS', 'IISWC', 'ISLPED', 'ISPASS',
    'ACNS', 'ACSAC', 'ASIACCS', 'ASIACRYPT', 'CHES', 'CODASPY', 'CSF', 'DSN', 'ESORICS', 'EuroS&P', 'FC', 'FSE',
    'ANCS', 'CCGRID', 'CLOUD', 'CLUSTER', 'DISC', 'EURO-PAR', 'ICDCS', 'ICN', 'ICNP', 'ICPP', 'IMC', 'IPDPS', 'IPSN',
    'ASONAM', 'BIGDATA', 'CIDR', 'DASFAA', 'EDBT',
    'CC', 'CCC', 'CONCUR', 'CPM', 'CSCW', 'DLT', 'ECOOP', 'EMSOFT', 'ESA', 'ESOP', 'FASE', 'FM',
    'ICALP', 'LCTES', 'SAS', 'STACS', 'TACAS'
)
ON DUPLICATE KEY UPDATE ratingId = @second_rating_id;
