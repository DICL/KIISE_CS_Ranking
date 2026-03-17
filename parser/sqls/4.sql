DELETE FROM all_publication WHERE title like 'Poster:%';
DELETE FROM all_publication WHERE title like 'POSTER:%';
DELETE FROM all_publication WHERE title like 'Demo:%';
DELETE FROM all_publication WHERE title like 'Poster Abstract:%';
DELETE FROM all_publication WHERE title like '%: poster abstract';

INSERT INTO publication (author, title, year, conferenceId)
SELECT DISTINCT p.author, p.title, p.year, c.id
FROM all_publication p
LEFT JOIN author a ON p.author = a.name
JOIN conference c ON LOWER(p.conference_acronym) = LOWER(c.acronym)
WHERE a.country = 'kr' AND p.title IS NOT NULL;

INSERT INTO statistics (country, year, count, conferenceId)
SELECT a.country, p.year, COUNT(*), c.id
FROM all_publication p
LEFT JOIN author a ON p.author = a.name
JOIN conference c ON LOWER(p.conference_acronym) = LOWER(c.acronym)
WHERE p.year IS NOT NULL
GROUP BY a.country, p.year, c.id
ON DUPLICATE KEY UPDATE count = statistics.count + VALUES(count);


-- 1. (2020, 'FIRST') 및 (2024, 'SECOND')가 rating 테이블에 없으면 추가
INSERT IGNORE INTO rating (year, grade) VALUES (2024, 'FIRST'), (2024, 'SECOND');

-- 2. @first_rating_id, @second_rating_id 변수에 해당 등급의 id 저장
SET @first_rating_id = (SELECT id FROM rating WHERE year = 2024 AND grade = 'FIRST');
SET @second_rating_id = (SELECT id FROM rating WHERE year = 2024 AND grade = 'SECOND');

INSERT INTO conference_rating (conferenceId, ratingId)
SELECT c.id, @first_rating_id
FROM conference c
WHERE c.acronym IN (
	'AAAI', 'ACL', 'ASE', 'ASPLOS', 'CAV', 'CCS', 'CHI', 'CIKM', 'CONEXT',
'CRYPTO', 'CVPR', 'DAC', 'ECCV', 'EMNLP', 'EUROCRYPT', 'EuroSys', 'FOCS',
'SIGSOFT', 'HPCA', 'ICCV', 'ICDE', 'ICDM', 'ICFP', 'ICLR', 'ICML', 'ICSE',
'INFOCOM', 'ISCA', 'ISMAR', 'ISMB', 'ISSTA', 'KDD', 'LICS', 'MICCAI', 'MICRO',
'MobiCom', 'MobiSys', 'NAACL', 'NDSS', 'NeurIPS/NIPS', 'OOPSLA', 'OSDI',
'PACT', 'PLDI', 'PODC', 'PODS', 'POPL', 'PPoPP', 'RTAS', 'RTSS', 'S&P', 'SC',
'SIGCOMM', 'SIGGRAPH', 'SIGGRAPH-ASIA', 'SIGIR', 'SIGMETRICS', 'SIGMOD',
'SOCG', 'SODA', 'SOSP', 'STOC', 'UBICOMP', 'UIST', 'USENIX ATC', 'USENIX FAST',
'USENIX NSDI', 'USENIX Security', 'VIS', 'VLDB', 'VR', 'WSDM', 'WWW'
)
ON DUPLICATE KEY UPDATE ratingId = @first_rating_id;

INSERT INTO conference_rating (conferenceId, ratingId)
SELECT c.id, @second_rating_id
FROM conference c
WHERE c.acronym IN (
'AAMAS', 'ACCV', 'ACL Findings', 'ACNS', 'ACSAC', 'AISTATS', 'ANCS', 'ASIACCS',
'ASIACRYPT', 'ASONAM', 'BCB', 'BIBM', 'BIGDATA', 'BMVC', 'CASES', 'CC', 'CCC',
'CCGRID', 'CGO', 'CHES', 'CIDR', 'CLOUD', 'CLUSTER', 'CODASPY', 'CODES+ISSS',
'COLING', 'COLT', 'CONCUR', 'CoNLL', 'CoRL', 'CPM', 'CSCW', 'CSF', 'DASFAA',
'DATE', 'DISC', 'DLT', 'DSN', 'EACL', 'ECCB', 'ECOOP', 'ECRTS', 'EDBT', --
'EMNLP Findings', 'EMSOFT', 'ESA', 'ESOP', 'ESORICS', 'EG', 'EURO-PAR',
'EuroS&P', 'EuroVis', 'FASE', 'FC', 'FCCM', 'FM', 'FPGA', 'FPL', 'FSE', 'HPDC',
'i3D', 'ICALP', 'ICASSP', 'ICCAD', 'ICCD', 'ICCPS', 'ICDCS', 'ICN', 'ICNP',
'ICPP', 'ICRA', 'ICS', 'FSEICSME', 'ICSOC', 'ICST', 'ICWS', 'ICWSM', 'IISWC',
'IJCAI', 'IJCNLP', 'IMC', 'InterSpeech', 'IPDPS', 'IPMI', 'IPSN', 'IROS',
'ISAAC', 'ISLPED', 'ISPASS', 'ISSRE', 'ISWC', 'IUI', 'LCTES', 'MASCOTS',
'MASS', 'MFCS', 'MIDDLEWARE', 'MLSys', 'MM', 'MMsys', 'MobiHoc', 'MODELS',
'MSR', 'MSST', 'NAACL Findings', 'NOMS', 'PAKDD', 'PAM ', 'PERCOM', 'PETS ',
'PG', 'PKC', 'PKDD', 'PSB', 'RAID', 'RE', 'RECOMB', 'RecSys', 'RSS', 'SANER',
'SAS', 'SCA', 'SDM', 'SECON', 'SenSys', 'SGP', 'SOCC', 'SOUPS', 'SPAA', 'SRDS',
'STACS', 'SWAT', 'SYSTOR', 'TACAS', 'UAI', 'VMCAI', 'VRST', 'WACV', 'WADS',
'WHC', 'WiOpt', 'WiSec', 'WoWMoM'
)
ON DUPLICATE KEY UPDATE ratingId = @second_rating_id;
