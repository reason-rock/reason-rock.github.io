---
title: C++ internal compiler error 해결
date: 2022-12-10 13:53:11 +9:00
categories: [Linux, Ubuntu]
tags: [C++, PCL, 스왑 메모리, 우분투]
---

열심히 PCL을 빌드하며, 온갖 에러들을 헤치고 이젠 무조건 된다! 라는 생각을 하는 순간
`c++: internal compiler error`를 맞닥뜨렸다.

다행히(?) 내 경우는 메모리 쪽 문제로 보고 스왑 메모리를 재설정했다.

그런데 이 글 보고 internal compiler error 뜰 때마다 스왑을 늘리면 곤란하다. 일단 빌드가 뻗은 직후에 아래부터 확인해 보자.

```bash
free -h
swapon --show
journalctl -k -b | grep -Ei 'out of memory|oom-kill|killed process'
```

빌드하다 뻗은 시간에 `cc1plus`가 메모리 부족으로 죽었다는 로그가 있는지 본다. 빌드가 이미 끝장난 다음에 free를 쳐보면 정작 메모리를 잡아먹던 놈이 죽고 없으니 여유가 있을 수도 있다.

PCL 빌드하던 폴더(CMakeCache.txt가 있는 곳)에서

```bash
cmake --build . --parallel 1
```

한 번에 하나씩만 빌드해 보자. make로 하고 있었으면 `make -j1`이다. 느리다. 그래도 처음부터 다시 빌드하는 것보다는...

당시에는 /swapfile을 8GiB로 다시 만들었다. 기존 글에는 swapoff부터 해놨는데, 메모리가 모자란 상황에서 쓰고 있던 스왑까지 한꺼번에 꺼버릴 수 있어 해당 명령은 뺐다.

```bash
grep SwapTotal /proc/meminfo
```

위 명령은 전체 용량만 나온다. 파일을 늘렸는데 적용이 된 건지 궁금하면 앞의 `swapon --show`에서 파일 이름과 SIZE를 같이 확인하면 된다.

반대로 하나씩 빌드해도 매번 같은 소스의 같은 줄에서 죽고 메모리 부족 로그도 없다면, 일단 스왑은 놔두고 컴파일러 버전과 에러 전문부터 챙기자.
