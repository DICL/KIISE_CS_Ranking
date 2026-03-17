CREATE TABLE IF NOT EXISTS all_publication (id INT AUTO_INCREMENT PRIMARY KEY, 
        author VARCHAR(255), 
        title TEXT,
        country VARCHAR(5),
        year INT,
        area VARCHAR(20)
        );

INSERT INTO conference (acronym, fullName, category) VALUES
-- AI Conferences 
('AAAI', 'AAAI Conference on Artificial Intelligence', 'AIML'),
('ACL', 'Annual Meeting of the Association for Computational Linguistics', 'AIML'),
('ASE', 'IEEE/ACM International Conference On S Automated Software Engineering', 'AIML'),
('CVPR', 'Conference on Computer Vision and Pattern Recognition', 'AIML'),
('ECCV', 'European Conference on Computer Vision', 'AIML'),
('EMNLP', 'Empirical Methods in Natural Language Processing', 'AIML'),
('ICML', 'IEEE International Conference on Machine Learning', 'AIML'),
('NAACL', 'Conference of the North American Chapter of the Association for Computational Linguistics: Human Language Technologies', 'AIML'),
('NeurIPS/NIPS', 'Conference on Neural Information Processing Systems', 'AIML'),
('ICCV', 'IEEE/CVF International Conference on Computer Vision', 'AIML'),
('ICLR', 'International Conference on Learning Representations', 'AIML'),
('MICCAI', 'International Conference on Medical Image Computing and Computer Assisted Intervention', 'AIML'),
-- Computer Architecture (컴퓨터구조) Conferences
('ASPLOS', 'Architectural Support for Programming Languages and Operating Systems', 'ARCH'),
('HPCA', 'International Symposium on High-Performance Computer Architecture', 'ARCH'),
('ISCA', 'ACM International Symposium on Computer Architecture', 'ARCH'),
('MICRO', 'IEEE International Symposium on Microarchitecture', 'ARCH'),

-- Security (정보보안) Conferences
('CCS', 'ACM Conference on Computer and Communications Security', 'INFOSEC'),
('CRYPTO', 'International Cryptology Conference', 'INFOSEC'),
('EUROCRYPT', 'International Conference on the Theory and Applications of Cryptographic Techniques', 'INFOSEC'),
('NDSS', 'USENIX Network & Distributed System Security Symposium', 'INFOSEC'),
('S&P', 'IEEE Symposium on Security and Privacy', 'INFOSEC'),
('USENIX Security', 'USENIX Security Symposium', 'INFOSEC'),

-- Networking (네트워크) Conferences
('CONEXT', 'ACM International Conference on Emerging Networking Experiments and Technologies', 'NET'),
('INFOCOM', 'IEEE Conference on Computer Communications', 'NET'),
('MobiCom', 'ACM International Conference on Mobile Computing and Networking', 'NET'),
('MobiSys', 'ACM International Conference on Mobile Systems, Applications, and Services', 'NET'),
('SIGCOMM', 'ACM Conference on Applications, Technologies, Architectures, and Protocols for Computer Communication', 'NET'),
('WWW', 'World-Wide Web Conference', 'NET'),
('UBICOMP', 'ACM International Joint Conference on Pervasive and Ubiquitous Computing', 'NET'),

-- Systems (시스템) Conferences
('OSDI', 'USENIX Symposium on Operating Systems Design and Implementation', 'SYSDB'),
('SOSP', 'ACM SIGOPS Symposium on Operating Systems Principles', 'SYSDB'),
('EuroSys', 'European Conference on Computer Systems', 'SYSDB'),
('RTAS', 'IEEE Real-Time and Embedded Technology and Applications Symposium', 'SYSDB'),
('RTSS', 'IEEE Real-Time Systems Symposium', 'SYSDB'),
('USENIXATC', 'USENIX Annual Technical Conference', 'SYSDB'),
('NSDI', 'USENIX Symposium on Networked Systems Design and Implementation', 'SYSDB'),
('SC', 'ACM/IEEE International Conference for High Performance Computing, Networking, Storage, and Analysis', 'SYSDB'),   
('FAST', 'USENIX Conference on File and Storage Technologies', 'SYSDB'),
('PODC', 'ACM Symposium on Principles of Distributed Computing', 'SYSDB'),

-- Databases (데이터베이스) Conferences
('CIKM', 'ACM Conference on Information and Knowledge Management', 'SYSDB'),
('ICDE', 'IEEE International Conference on Data Engineering', 'SYSDB'),
('ICDM', 'IEEE International Conference on Data Mining', 'SYSDB'),
('SIGMOD', 'ACM SIGMOD International Conference on Management of Data', 'SYSDB'),
('VLDB', 'International Conference on Very Large DataBases', 'SYSDB'),
('PODS', 'ACM SIGMOD-SIGACT-SIGART Symposium on Principles of Database Systems', 'SYSDB'),
('KDD', 'ACM SIGKDD Conference on Knowledge Discovery and Data Mining', 'SYSDB'),
('WSDM', 'ACM International Conference on Web Search and Data Mining', 'SYSDB'),
-- Theory (컴퓨팅 이론) Conferences
('CAV', 'International Conference on Computer-Aided Verification', 'COMTH'),
('FOCS', 'IEEE Symposium on Foundations of Computer Science', 'COMTH'),
('LICS', 'ACM Symposium on Logic in Computer Science', 'COMTH'),
('POPL', 'ACM-SIGACT Symposium on Principles of Programming Languages', 'COMTH'),
('SODA', 'ACM Symposium on Discrete Algorithms', 'COMTH'),
('STOC', 'ACM Symposium on Theory of Computing', 'COMTH'),
('PACT', 'International Conference on Parallel Architectures and Compilation Techniques', 'COMTH'),
('PLDI', 'ACM SIGPLAN Conference on Programming Language Design and Implementation', 'COMTH'),
('PPoPP', 'ACM SIGPLAN Symposium on Principles and Practice of Parallel Programming', 'COMTH'),

-- Etc (기타) Conferences
('SIGSOFT', 'ACM SIGSOFT International Symposium on the Foundations of Software Engineering', 'COMTH'),
('ICFP', 'ACM SIGPLAN International Conference on Functional Programming', 'COMTH'),
('ICSE', 'International Conference on Software Engineering', 'COMTH'),
('IMC', 'ACM Internet Measurement Conference', 'COMTH'),
('ISSTA', 'ACM SIGSOFT International Symposium on Software Testing and Analysis', 'COMTH'),
('OOPSLA', 'ACM SIGPLAN Conference on Object-Oriented Programming, Systems, Languages, and Applications', 'COMTH'),
('SIGMETRICS', 'ACM SIGMETRICS International Conference on Measurement and Modeling of Computer Systems', 'COMTH'),
('SoCC', 'ACM Symposium on Cloud Computing', 'COMTH'),
('UIST', 'ACM User Interface Software and Technology Symposium', 'COMTH'),
('VIS', 'IEEE Visualization Conference', 'COMTH'),
('CHI', 'ACM Conference on Human Factors in Computing Systems', 'COMTH'),
('DAC', 'Design Automation Conference', 'COMTH'),
('ISMAR', 'IEEE International Symposium on Mixed and Augmented Reality', 'COMTH'),
('ISMB', 'Intelligent Systems for Molecular Biology', 'COMTH'),
('SIGGRAPH', 'ACM SIG International Conference on Computer Graphics and Interactive Techniques', 'COMTH'),
('SIGGRAPH-ASIA', 'ACM SIG International Conference on Computer Graphics and Interactive Techniques', 'COMTH'),
('SIGIR', 'ACM International Conference on Research and Development in Information Retrieval', 'COMTH'),
('SOCG', 'Annual Symposium on Computational Geometry', 'COMTH'),
('VR', 'IEEE Virtual Reality Conference', 'COMTH');



