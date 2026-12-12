---
title: 깃허브 블로그 댓글기능 추가(jekyll chirpy + giscus) 
date:  2025-03-22 20:53:11 +9:00
categories: [Projects, GitHub Blog]
tags: [깃허브 블로그, Jekyll, Chirpy, giscus]
---

처음에는 Disqus가 가장 위에 노출되길래 이걸 하려고 했는데 가입하자마자 탈퇴하게 된다.

그래서 giscus를 가지고 해보기로 했고,

의외로 가이드가 잘 되어 있었다.

<https://giscus.app/ko>

한국어 가이드가 있고
레포 이름을 입력해주면 된다.
그 전에

<https://github.com/apps/giscus>

에서 앱을 설치해주어야 한다고 한다. 깃허브에서 앱은 생소한 개념인데...

적용할 레포 하나에만 접근하도록 해주었다.

레포에 들어가서 Settings → General → Features에 있는 Discussions도 켜준다. 레포 위쪽에 Discussions 탭이 생기면 된다.

giscus 설정 페이지에 레포 주소를 통째로 붙여넣는 게 아니고 내 경우 `reason-rock/reason-rock.github.io`까지만 넣었다. 글마다 댓글이 따로 달려야 하니 이 블로그에서는 페이지 경로(pathname)로 구분한다.

그 뒤로는 쉽다.

만들어진 스크립트에서 `data-repo-id` 값은 `repo_id`에, `data-category-id` 값은 `category_id`에 이런 식으로 `_config.yml`의 comments 아래 giscus 항목을 채워준다.
optional은 하나도 안건드려도 괜찮다.

하지만 함정이 한가지 있다.

당시 쓰던 버전에서는 `provider: giscus`로 해도 안 돼서 `active: giscus`로 바꿔줬다.

**250402 내용추가** - 개발환경을 최신버전으로 갈아엎었더니 오히려 provider가 작동한다.

이럴 때는 테마에서 `site.comments.provider`를 쓰는지 `site.comments.active`를 쓰는지 검색해보는 게 빠르다. 둘 다 바꿔가면서 새로고침만 하고 있으면... 일단 `_config.yml`을 바꿨으면 jekyll serve부터 껐다 켜자.
