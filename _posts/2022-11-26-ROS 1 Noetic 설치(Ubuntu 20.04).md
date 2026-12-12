---
title: ROS 1 Noetic 설치(Ubuntu 20.04)
date: 2022-11-26 10:53:11 +9:00
categories: [Linux, ROS1]
tags: [ROS, ROS1, noetic, 우분투 20.04]
---

텐서플로우 gpu 설정을 위한 삽질 과정에서 우발적으로 우분투 싹 밀고 22.04로 올렸다가 보기좋게 실패한 후 다시 20.04로 내려왔다.
물론 백업따위 해두지 않았기에, ros를 다시 설치해야 했다.

이럴 때 마다 매번 ROS 위키를 찾아 들어가기 귀찮아서 이참에 아예 여기 저장하기로 했다.

참고로 Noetic은 2025년 5월 31일에 공식 지원이 끝났다. 여기 적은 건 20.04에서 예전 프로젝트를 다시 돌릴 때 쓰는 방법이다. 24.04에 새로 설치하는 거라면 ROS 2 Jazzy 쪽 안내를 보면 된다. [ROS Noetic 지원 종료 안내](https://index.ros.org/r/message_runtime/) · [ROS 2 Jazzy Ubuntu 설치 안내 원본](https://github.com/ros2/ros2_documentation/blob/jazzy/source/Installation/Ubuntu-Install-Debs.rst)

## 1. repository 추가

```bash
lsb_release -cs
dpkg --print-architecture
```

첫 줄에 `focal`이 나오면 20.04다. 예전에는 `apt-key`로 넣었는데 지금은 저장소 설정과 키를 함께 설치하는 `ros-apt-source`가 있다. 아래는 Focal용 1.3.0 파일을 받는 예제다. `ros-latest.list`를 예전에 만들어 뒀다면 아래를 그대로 또 추가하기 전에 키 이전 안내를 먼저 본다. [ROS APT 소스 패키지 릴리스](https://github.com/ros-infrastructure/ros-apt-source/releases/tag/1.3.0) · [ROS 저장소 서명 키 이전 안내](https://discourse.openrobotics.org/t/ros-signing-key-migration-guide/43937)

```bash
sudo apt update
sudo apt install curl
mkdir -p "$HOME/ros-apt-setup"
cd "$HOME/ros-apt-setup"
curl --fail --location --output ros-apt-source_1.3.0.focal_all.deb \
  https://github.com/ros-infrastructure/ros-apt-source/releases/download/1.3.0/ros-apt-source_1.3.0.focal_all.deb &&
  sudo apt install ./ros-apt-source_1.3.0.focal_all.deb &&
  sudo apt update &&
  apt-cache policy ros-noetic-desktop-full
```

제대로 잡혔으면 마지막 `Candidate`에 버전이 나온다. `(none)`이면 설치부터 다시 누르기 전에 위에서 출력한 버전·아키텍처랑 `apt update` 에러를 확인해보자.

## 2. 설치하고 roscore 띄우기

```bash
sudo apt install ros-noetic-desktop-full
source /opt/ros/noetic/setup.bash
rosversion -d
roscore
```

`rosversion -d`에서 `noetic`이 나오면 된다. `roscore`는 그대로 띄워두고 다른 터미널에서 아래를 실행한다.

```bash
source /opt/ros/noetic/setup.bash
rostopic list
rostopic type /rosout_agg
```

`/rosout_agg`가 보이고 타입이 `rosgraph_msgs/Log`면 일단 ROS 마스터에 연결된 것이다. 매번 불러오기 귀찮다면 Noetic만 쓰는 셸 설정에 `source /opt/ros/noetic/setup.bash`를 넣어둘 수 있다. Foxy랑 같이 쓴다면 터미널을 따로 열어두는 편이 덜 헷갈린다. [같은 Ubuntu 20.04에서 Foxy를 설정한 글]({% post_url 2022-11-26-ROS 2 Foxy 설치(Ubuntu 20.04) %})
