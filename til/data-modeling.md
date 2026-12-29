# E-R Model 설계하기

1. Design Process overview
2. The Entity-Relationship Model
3. Complex Attributes
4. Mapping Cardinalities
5. Primary Key
6. Removing Redundant Attributes in Entity Sets
7. Reducing E-R Diagram to Relational Schemas
8. Extended E-R Features
9. Entity-Relationship Design Issues
10. Alternative Notations for Modeling data
11. Other Aspects of Database Design
12. Summary

![E-R Model 개념 지도](../assets/til/data-modeling/er-model-concept-map.png)

## Design Process overview

설계단계
1. 요구사항 분석 (BRS,StRS,SRS)
	1. 데이터 소비자는 누구인가?
	2. 이 도메인의 전문가는 누구인가?
2. 개념 설계 E-R diagram
	1. 데이터베이스에 표현할 엔티티 ex) Customers
	2. 엔티티의 속성 ex) customer_id, basket_id, name, address
	3. 엔티티 사이의 관계 ex) basket_id
	4. 엔티티와 관계에 걸리는 제약 조건 ex) address should be ~~
3. 기능 요구사항 확인
	1. 데이터에 대해 수행할 연산의 종류 ex) CRUD + transaction 단위
4. 구현 단계로의 이행
	1. 논리 설계 관계 스키마로 변환
	2. 물리 설계 인덱스 구조 선택 및 파일구성


무엇이 Entity이고, 무엇이 Relations인가?

Entity : 다른 것과 뚜렷하게 구별되는 대상 - 명사
Relations : 그 대상 간의 연결 - 동사

피해야할 것은 

1. 중복
2. 불완전성


E-R Diagram의 3요소
1. Entity, Entity Set
	1. 엔티티는 실세계에서 다른 모든 객체와 구별되는 "대상" 또는 "객체"
	2. 엔티티 set은 같은 속성을 공유하는 entity의 집합
	3. 엔티티 집합의 외연(extension)은 엔티티 집합에 실제로 속한 엔티티
		1. 집합론에서 개념이 품는 공통 성질, 특징 (attribute)가 내포이고
		2. 그 성질을 만족하는 실제 대상의 범위
		3. 외연이 넓어질수록 내포는 줄어듦
2. Relationship set
3. attribute

관계
관계 집합 -> 다이아몬드
관계 인스턴스
관계 집합은 n>=2의 개체 집합 사이의 수학적 릴레이션

개체 집합 사이의 연관을 참여(participation)이라고 함
역할(role) 관계에서 개체가 행하는 기능

재귀관계집합도 존재 -> 동일한 개체간의 관계

관계는 설명 속성을 가질 수 있음

보통은 이진 관계 집합 (binary relationship set)
더 나아가서는 삼진 관계 집합 (ternary relationship set)

6.3 복합속성

1. 단순속성
2. 복합속성
3. 단일값 속성(single valued attribute)
4. 다중값 속성(multivalued attribute)
5. 유도 속성

6.4 대응 카디널리티

대응 카디널리티(mapping cardinality) or 카디널리티 비율(cardinality ratio)

개체집합 A와 B 사이의 이진 관계 집합 R에서 대응 카디널리티는 다음 중 하나
1. 일대일
2. 일대다
3. 다대일
4. 다대다

화살표는 일쪽에다 그린다

instructor 1---* student 이면 교수자가 1, 학생이 다
교수자 한명이 여러 학생을 가르칠 수 있지만, 학생 하나는 교수 하나가 최대

전체 참여, 부분 참여 -> 0에 대한 내용임

![advisor 카디널리티](../assets/til/data-modeling/advisor-cardinality.png)


이걸 해석하는 방법은
교수는 부분참여(좌측의 0을 보고)이면서 advisor 관계집합에 여러번 등장할 수 있음
학생은 전체참여(좌측의 1을 보고)이면서 advisor 관계집합에 정확히 한번만 등장할 수 있음
이걸 통해 instructor 1---* student로 일대다 관계라고 판단해야함
즉, 교수는 학생을 0명에서 n명 지도할 수 있고, 학생은 반드시 지도교수가 필요하다 이렇게 판단

6.5 주 키

핵심은 관계에 참여하는 개체집합의 PK의 합집합과 관계의 속성까지
E-R에서는 FK의 자리를 관계가 대체한다

다대다 관계의 경우, 주 키의 합집합은 최소의 수퍼키 이므로 주키로 선택한다 ex) 여러 교수가 여러 학생을 지도하는 상황에서 주키는 (professor_id,student_id)를 사용가능
일대다, 다대일 관계일 경우 다쪽의 주키는 최소 수퍼키이며 주키로 사용된다. ex) 한 교수가 여러 학생을 지도하는 상황에서 주키는 student_id를 사용가능
일대일 관계의 경우 참여하는 개체집합 중 어느 한쪽의 주키가 최소 수퍼키를 형성 ex) 교수 한명이 한 학생만 가르침 주키는 professor_id or student_id

비이진 관계(삼진 관계 혹은 그 이상)의 경우, 만약 카디널리티 제약 조건이 없다면 합집합 슈퍼키가 유일한 후보키, 주키

만약 카디널리티가 존재하는 

정리하자면, 비이진 관계에서 카디널리티 제약을 E-R모델만으로 명확히 설명하는 것은 좀 어렵고, 어차피 개념적 설계이니까, 함수종속으로 명확히 한다는거지? 그럼 사실 실제 업무에서는 함수 종속으로 설계 한다음에, 논리, 물리에서는 정규화 진행하면서 자동으로 쪼개지니까 이정도만 하고 넘어갈까?

쪼갠 테이블들을 다시 조인했을 때 원래 데이터가 정확히 복원되는가?
n항 관계


함수종속(FD) 2NF, 3NF, BCNF X가 정해지면 Y는 하나
다치종속(MVD) 4NF 서로 독립된 다중값 두 개를 한 테이블에 묶어서 생기는 중복
조인종속(JD) 5NF 이항 사실들로부터 삼항 사실이 유도되는 경우

무손실 분해는 모든 정규화 단계에서 요구되는 단계이지만 1NF~BCNF까지는 함수종속 기준 분해가 무손실이 보장되기 때문에 평소에 의식하지 않음

4NF 위반
상품 옵션 판매가능한 색상 목록, 판매 가능한 사이즈 목록

필요할 때 JOIN으로 계산하면 되는 카티션 곱을 미리 계산해서 테이블에 저장한 것이 문제다

상품이 정해지면 색상의 집합이 정해지고,  그 집합은 사이즈와 상관없다
product ->> color
product ->> size

6.5.3 약한 개체 집합

약한 엔티티는 존재 종속 and 식별 종속

1. 존재 종속
	1. 소유자가 없으면 존재할 수 없다
2. 식별 종속
	1. 소유자의 키를 빌려야 식별된다

개념에서는 이중 사각형, 이중 마름모, 점선 밑줄로 표현
논리에서는 소유자의 PK가 FK이면서 동시에 PK의 일부 -> 식별관계
물리에서는 ON DELETE CASCADE로 존재 종속 강제

6.6 개체 집합에서 중복 속성 제거하기

6.7.2 복합, 다중값 속성
복합 속성은 구성 속성마다 칼럼으로
다중값 속성은 별도 테이블로, PK는 (소유 엔티티의 PK, 값)
유도속성은 저장하지 않는다

6.7.3 약한 엔티티
소유자의 PK + 구별자를 합쳐 PK로 삼고 소유자의 PK에는 FK와 ON DELETE CASCADE를 건다

6.7.4 관계 집합
참여 엔티티들의 (PK와 서술 속성)으로 테이블을 만들고, PK는 카디널리티로 정한다

6.7.5 스키마 중복
식별관계의 테이블은 만들지 않는다. 어차피 약한 엔티티의 테이블에 이미 정보가 전부 들어가있기 때문

6.7.6 스키마 결합
다대일 관계 테이블은 "다"쪽 테이블에 FK 칼럼으로 합친다. 
전체 참여면 NOT NULL
부분 참여면 NULL 허용

ex) 학생  \*---1 교수이면 학생 테이블에 FK로 들어간다?


6.9 설계 쟁점

6.9.1 흔한 실수 3가지
1. 다른 엔티티의 PK를 속성으로 넣는 것
2. 관계 집합에 참여 엔티티의 PK를 속성으로 또 넣는 것
3. 여러 값이 필요한 곳에 단일값 속성을 쓰는 것

6.9.2, 6.9.3 엔티티로 할지, 속성으로 할지, 관계로 할지
1. 전화번호를 속성으로 할지 엔티티로 둘지
2. 주문을 관계로 둘지, 엔티티로 둘지

6.9.4 이항관계와 n항 관계

삼항관계를 엔티티로 바꿔 이항 관계로 표현하는 방법

---
[목차로](../README.md)
