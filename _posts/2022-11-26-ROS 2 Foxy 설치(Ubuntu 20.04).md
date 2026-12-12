---
title: ROS 2 Foxy 설치(Ubuntu 20.04)
date: 2022-11-26 10:53:11 +9:00
categories: [Linux, ROS2]
tags: [ROS, ROS2, Foxy, 우분투 20.04]
---

텐서플로우 gpu 설정을 위한 삽질 과정에서 우발적으로 우분투 싹 밀고 22.04로 올렸다가 보기좋게 실패한 후 다시 20.04로 내려왔다.
물론 백업따위 해두지 않았기에, ros2를 다시 설치해야 했다.

이럴 때 마다 매번 ROS 위키를 찾아 들어가기 귀찮아서 이참에 아예 여기 저장하기로 했다.

Foxy도 이제는 공식 지원이 끝났다. 아래는 20.04에 예전 프로젝트를 다시 띄울 때 보는 기록이다. 24.04에 새로 설치하는 경우는 Jazzy 쪽 안내를 보면 된다. [Foxy 공식 설치 문서 원본](https://github.com/ros2/ros2_documentation/blob/foxy/source/Installation/Ubuntu-Install-Debians.rst) · [ROS 2 Jazzy Ubuntu 설치 안내 원본](https://github.com/ros2/ros2_documentation/blob/jazzy/source/Installation/Ubuntu-Install-Debs.rst)

## 1. 로케일 세팅

```bash
lsb_release -cs
locale charmap
```

첫 줄에 `focal`, 둘째 줄에 `UTF-8`이 나오면 된다. UTF-8이 아니면 지금 터미널에서 `export LC_ALL=C.UTF-8`을 해주고 다시 확인한다.

## 2. repository 추가

Noetic 쪽은 `ros-apt-source`였는데 Foxy는 `ros2-apt-source`다. 아래는 Focal용 1.3.0 파일을 받는 예제다. `ros2-latest.list`나 `ros2.list`가 이미 있다면 같은 저장소를 또 추가하기 전에 키 이전 안내를 확인한다. [ROS APT 소스 패키지 릴리스](https://github.com/ros-infrastructure/ros-apt-source/releases/tag/1.3.0) · [ROS 저장소 서명 키 이전 안내](https://discourse.openrobotics.org/t/ros-signing-key-migration-guide/43937)

```bash
sudo apt update
sudo apt install curl
mkdir -p "$HOME/ros-apt-setup"
cd "$HOME/ros-apt-setup"
curl --fail --location --output ros2-apt-source_1.3.0.focal_all.deb \
  https://github.com/ros-infrastructure/ros-apt-source/releases/download/1.3.0/ros2-apt-source_1.3.0.focal_all.deb &&
  sudo apt install ./ros2-apt-source_1.3.0.focal_all.deb &&
  sudo apt update &&
  apt-cache policy ros-foxy-desktop
```

마지막 명령에서 `Candidate`에 버전이 나오는지 본다. `(none)`이면 우분투 버전을 다시 확인하고, `apt update`에서 나온 에러를 먼저 봐야 한다.

## 3. 진짜 설치하고 예제로 확인

설치 확인은 개인적으로 ros2에서 제일 마음에 드는 부분이다. 설치하고 첫 번째 터미널에서 talker를 띄운다.

```bash
sudo apt install ros-foxy-desktop
source /opt/ros/foxy/setup.bash
printf '%s\n' "$ROS_DISTRO"
ros2 run demo_nodes_cpp talker
```

두 번째 터미널에서는 listener를 띄운다.

```bash
source /opt/ros/foxy/setup.bash
ros2 run demo_nodes_py listener
```

한쪽에서 `Publishing`, 다른 쪽에서 `I heard`가 계속 나오면 된다. listener가 조용하면 두 터미널에서 `ROS_DISTRO`가 둘 다 `foxy`인지, `ROS_DOMAIN_ID`가 양쪽에서 같은지 확인해보자. Noetic까지 같이 쓰고 있다면 한 터미널에 두 `setup.bash`를 다 부르지 말고 따로 열어둔다. [ROS 1 Noetic 설치 기록]({% post_url 2022-11-26-ROS 1 Noetic 설치(Ubuntu 20.04) %})

끝!
