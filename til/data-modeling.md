# E-R Model 설계하기

1. Design Process overview
2. The Entity-Relationship Model
3. Complex Attributes
4. Mapping Cardinalities
5. Pimary Key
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
		3. 외연이 넓어질수록 내포는 줄어듬
2. Relationship set
3. attribute

---
[목차로](../README.md)
