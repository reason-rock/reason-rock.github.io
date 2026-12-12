---
title: 도전! SLAM 시리즈-외전 - SLAM pcd map 파일 간단히 보기
date: 2023-02-20 10:53:11 +9:00
categories: [Projects(Ko), SLAM]
tags: [PCL, SLAM, PCD]
---

SLAM을 통해 PCD 맵을 뽑아냈다.
그럼 이걸 보려면 어떻게 해야 할까?
많은 방법이 있지만 최대한 간단한 방법을 가지고 와봤다.

바로 pcl-tools에 내장된 pcl_viewer

처음 글 쓸 때는 python3-pcl부터 설치했는데, 가만 생각해보니 파이썬으로 뭘 할 것도 아니고 그냥 맵만 한번 열어볼 건데... 우분투에서는 `pcl-tools`에 실행파일이 들어있다.

```bash
sudo apt install pcl-tools
dpkg -L pcl-tools | grep /pcl_viewer$
```

두 번째 줄에서 `/usr/bin/pcl_viewer`가 나오면 준비 끝. PCD 파일이 있는 폴더에서 터미널을 연 후

```bash
ls -lh -- *.pcd
pcl_viewer GlobalMap.pcd
```

를 입력하면?

![pcl_viewer로 열어본 SLAM 맵](/assets/img/PCD_viewer/PCD_viewer.png)

맵을 바로 볼 수 있다.

GlobalMap.pcd는 내가 뽑아낸 파일 이름이다. 위에서 ls 했을 때 map.pcd가 나왔으면 `pcl_viewer map.pcd`로 열면 된다. 띄어쓰기가 들어갔으면 `pcl_viewer "Global Map.pcd"` 이런 식으로.

이미 저장해 둔 맵 한번 보겠다고 rosbag을 처음부터 다시 돌릴 필요가 없다. 끝!
