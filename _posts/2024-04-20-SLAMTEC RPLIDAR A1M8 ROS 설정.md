---
title: SLAMTEC RPLIDAR A1M8 ROS 설정
date: 2024-04-20 20:53:11 +9:00
categories: [Device Overview, LIDAR]
tags: [ROS, LIDAR, rplidar]
---

2D 라이다 중 가장 흔히 사용되는 RPLIDAR를 사용해보게 되었다.
아두이노, 라즈베리파이, 젯슨, 일반 PC등 다양한 환경에서 사용되는 제품 답게 ROS 드라이버 또한 지원되었다.

내가 사용한 모델은 USB로 연결하는 A1M8이고, 아래는 ROS 1 기준이다.

![RPLIDAR A1M8 장치](https://github.com/reason-rock/reason-rock.github.io/assets/98293904/f35ed5c9-099e-4ea0-9422-c2061b341ca9)

## 드라이버 받아서 빌드

워크스페이스 폴더의 `src`에 드라이버를 다운받아보자. 아래에는 Noetic을 불러오고 `rplidar_ws`를 새로 만드는 것까지 적어두었다. 기존 워크스페이스가 있으면 경로만 바꿔주면 된다. `catkin_make`는 `src` 안에서 돌리는 게 아니라 그 상위 폴더에서 돌린다. [Slamtec ROS 1 드라이버 안내](https://github.com/Slamtec/rplidar_ros)

```bash
source /opt/ros/noetic/setup.bash
mkdir -p "$HOME/rplidar_ws/src"
git clone https://github.com/Slamtec/rplidar_ros.git "$HOME/rplidar_ws/src/rplidar_ros"
cd "$HOME/rplidar_ws"
catkin_make
source devel/setup.bash
rospack find rplidar_ros
```

## USB가 어디에 잡혔는지 확인

```bash
ls -l /dev/ttyUSB* /dev/serial/by-id/
id -nG
```

다른 USB 시리얼 장치도 물려 있다면 라이다를 뺐다 꽂아보고 뭐가 하나 더 뜨는지 보면 된다. A1용 launch 파일은 기본값이 `/dev/ttyUSB0`, `115200`이다. 내 라이다가 `ttyUSB1`로 잡혔다면 받아둔 `rplidar_a1.launch`의 `serial_port`를 실제 이름으로 바꿔준다. [A1 launch 설정](https://github.com/Slamtec/rplidar_ros/blob/master/launch/rplidar_a1.launch)

장치는 보이는데 권한 에러가 나면 위의 `ls -l`과 `id -nG`로 그룹부터 확인해보자. 포트의 그룹이 `dialout`이고 내 목록에 없다면 `sudo usermod -aG dialout "$USER"`로 추가한 뒤 로그아웃했다가 다시 들어온다. 새 터미널에서 워크스페이스도 다시 불러주고 아래처럼 실행한다.

```bash
source "$HOME/rplidar_ws/devel/setup.bash"
roslaunch rplidar_ros view_rplidar_a1.launch
```

## rviz에서 scan 확인

rviz에서 scan 데이터를 확인할 수 있다. 화면이 비어 있으면 다른 터미널에서 scan이 실제로 들어오고 있는지 아래처럼 본다.

```bash
source "$HOME/rplidar_ws/devel/setup.bash"
rostopic type /scan
rostopic hz /scan
```

`sensor_msgs/LaserScan`이 나오고 `hz`에 숫자가 찍힌다면 일단 라이다 데이터는 오고 있는 것이다. 그럴 땐 RViz의 LaserScan 토픽을 `/scan`으로, Fixed Frame을 A1 예제 기본값인 `laser`로 맞춰본다.

![RPLIDAR 스캔 실행 화면](https://github.com/reason-rock/reason-rock.github.io/assets/98293904/453d7085-f499-488b-80d9-d9d670bb5731)
![RViz에서 확인한 RPLIDAR 스캔](https://github.com/reason-rock/reason-rock.github.io/assets/98293904/4d369b73-c851-4566-9d05-36550d70c396)
