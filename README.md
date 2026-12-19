# Momengle

![하늘섬과 자모 블록을 배경으로 Momengle 로고와 게임 소개 문구가 있는 배너](docs/images/momengle-banner-logo.png)

> 친구들과 같은 공간에서 AR로 자음과 모음 블록을 모으고, 한글 단어를 조합해 점수를 겨루는 iOS 게임입니다.

![Swift](https://img.shields.io/badge/Swift-5.0-orange)
![iOS](https://img.shields.io/badge/iOS-18.0-lightgrey)
![Xcode](https://img.shields.io/badge/Xcode-26.4-blue)


---

## 🗂 목차
- [소개](#소개)
- [프로젝트 기간](#프로젝트-기간)
- [기술 스택](#기술-스택)
- [주요 기능](#-주요-기능)
- [화면 구성](#-화면-구성)
- [폴더 구조](#폴더-구조)
- [팀 소개](#팀-소개)
- [테스트 방법](#테스트-방법)
- [프로젝트 문서](#프로젝트-문서)

---

## 📱 소개

방장이 공간을 스캔하고 친구들을 초대하면 게임이 시작돼요. 방 안에 나타난 자모를 모아 제한 시간 안에 단어를 만들고, 라운드가 끝나면 점수와 순위를 확인할 수 있어요.


## 📆 프로젝트 기간

- 전체 기간: `2026.05.06 - 2026.06.12`
- 개발 기간: `YYYY.MM.DD - YYYY.MM.DD`


## 🛠 기술 스택

- Swift / SwiftUI / UIKit
- 아키텍처: MVVM
- 기타 도구: Figma, Notion


## 🌟 주요 기능

- **공간 스캔과 친구 초대** · 방장이 공간을 스캔하고 같은 공간의 친구들과 게임을 시작해요.
- **AR 자모 수집** · 공간에 떠 있는 자음·모음 블록을 찾아 카드로 모아요.
- **단어 조합과 순위 확인** · 모은 자모로 단어를 제출하고 라운드가 끝나면 점수와 순위를 확인해요.


## 🖼 화면 구성

| AR 자모 수집 | 단어 조합 | 결과 확인 |
| :---: | :---: | :---: |
| <img src="docs/images/ar-collect.jpg" alt="실내 AR 공간에 떠 있는 자음과 모음 블록" width="230"> | <img src="docs/images/word-builder.jpg" alt="수집한 자모를 선택해 단어를 제출하는 화면" width="230"> | <img src="docs/images/leaderboard.jpg" alt="플레이어별 점수와 순위를 보여주는 결과 화면" width="230"> |

*Figma 하이파이 디자인의 주요 플레이 화면입니다.*


## 🧱 폴더 구조

```
📦ProjectName
┣ 📂Feature
┃ ┣ 📂SceneA
┃ ┗ 📂SceneB
┣ 📂Core
┣ 📂UI
┣ 📂Test
┗ 📂Resources
```

## 🧑‍💻 팀 소개

| <img src="https://avatars.githubusercontent.com/u/162032369?v=4" width="100"> | <img src="https://avatars.githubusercontent.com/u/166011549?v=4" width="100"> | <img src="https://avatars.githubusercontent.com/u/189097885?v=4" width="100"> | <img src="https://avatars.githubusercontent.com/u/207114587?v=4" width="100"> | <img src="https://avatars.githubusercontent.com/u/139556438?v=4" width="100"> | <img src="https://avatars.githubusercontent.com/u/126876363?v=4" width="100"> |
| :--: | :--: | :--: | :--: | :--: | :--: |
| [김가은](https://github.com/9aeunnn) | [김현서](https://github.com/rlagustj07) | [박호연](https://github.com/HoYeonPark1221) | [윤문정](https://github.com/yuuuuuu32) | [이은지](https://github.com/oeunji) | [정홍섭](https://github.com/junghongseop) |
| 가니(Ganni) | 묭(Myong) | 리오르(Riolu) | 솜(Som) | 로시(Rossi) | 테오(Theo) |
| iOS Developer | iOS Developer | iOS Developer | Designer | iOS Developer | iOS Developer |

## ✅ 테스트 방법

1. 이 저장소를 클론합니다.
```bash
git clone https://github.com/yourteam/project.git
```
2. `Xcode`로 `.xcodeproj` 또는 `.xcworkspace` 열기
3. 시뮬레이터 환경 설정: iPhone 15 / iOS 17
4. `Cmd + R`로 실행 / `Cmd + U`로 테스트 실행


## 📎 프로젝트 문서
- [GitHub 협업 가이드]([링크](https://github.com/DeveloperAcademy-POSTECH/2026-C3-M12-Thek/wiki/GitHub-%ED%98%91%EC%97%85-%EA%B0%80%EC%9D%B4%EB%93%9C))
- [디자인 히스토리](링크)
- [기술 문서 (아키텍처 등)](링크)

