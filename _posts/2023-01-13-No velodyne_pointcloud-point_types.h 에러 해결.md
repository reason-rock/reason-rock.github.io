---
title: No velodyne_pointcloud/point_types.h 에러 해결
date: 2023-01-13 20:53:11 +9:00
categories: [Projects, SLAM]
tags: [velodyne, PCL, ROS1, noetic]
---

남이 짜놓은 패키지를 돌리는거는 어느정도 감을 잡은 것 같아 이제 PCL을 처음부터 차근차근 배워가고자 PCL 위키를 보고 따라하기 시작했다.

첫날부터 분명 ROS PCL 위키에 있는 예제 코드와 이곳저곳에서 줏어온 코드를 돌렸을 뿐인데 에러가 떴다.

```text
fatal error: velodyne_pointcloud/point_types.h: No such file or directory
```

## 알고보니 헤더 경로 문제

예전에 rviz로 시현까지 해 보았던 velodyne이었기에 패키지 문제는 아닐것이라 생각했는데 알고보니 해결책은 간단했다. Noetic에서는 예제에 있던 포인트 타입 헤더가 `velodyne_pcl` 쪽에 있었다. `velodyne_pointcloud` 패키지는 점군 변환에 여전히 쓰이고, 내가 바꿔야 했던 건 예제에서 헤더를 찾는 경로였다. [ROS의 velodyne_pcl 패키지 안내](https://index.ros.org/p/velodyne_pcl/) · [Velodyne 드라이버의 같은 오류 보고](https://github.com/ros-drivers/velodyne/issues/387)

```bash
source /opt/ros/noetic/setup.bash
sudo apt install ros-noetic-velodyne-pcl
dpkg -L ros-noetic-velodyne-pcl | grep '/point_types\.h$'
```

마지막에 `/opt/ros/noetic/include/velodyne_pcl/point_types.h`가 나오면 기존 include 한 줄을 아래처럼 바꿔주면 된다.

```cpp
#include <velodyne_pcl/point_types.h>
```

## 바꿨는데도 빌드가 안 되면

include를 바꿨는데도 못 찾으면 `CMakeLists.txt`의 `find_package(catkin REQUIRED COMPONENTS ...)` 목록에 `velodyne_pcl`이 있는지 본다. `package.xml`이 포맷 2라면 `<depend>velodyne_pcl</depend>`도 넣어준다. 다른 곳에서 `velodyne_pointcloud`를 쓰고 있으면 그 의존성까지 지울 필요는 없다.

```bash
cd "$HOME/catkin_ws"
catkin_make
```

워크스페이스 경로는 본인 것을 쓰면 된다. 내 경우는 헤더 경로를 바꾼 뒤 정상적으로 빌드됐다. 빌드가 됐는데도 RViz에 아무것도 안 나오면 `rostopic type /velodyne_points`에서 `sensor_msgs/PointCloud2`가 잡히는지 따로 확인해보자. [Velodyne ROS 드라이버](https://github.com/ros-drivers/velodyne)
