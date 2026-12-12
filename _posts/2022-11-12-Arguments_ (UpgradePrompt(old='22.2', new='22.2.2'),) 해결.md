---
title: Arguments (UpgradePrompt(old='22.2', new='22.2.2'),) 해결법
date: 2022-11-12 10:53:11 +9:00
categories: [Linux, Ubuntu]
tags: [Python, pip, 우분투]
---

pip 버전문제라는 것은 에러메세지를 보니 깨달았고, 쉽게 `pip3 install --upgrade pip`로 해결할 수 있을 줄 알았는데, 어림도 없었다. 결국 완전히 다 지우고 `get-pip.py`로 다시 설치해서 해결했다.

다시 보니 그때 먼저 확인했으면 좋았을 게 하나 있었다. 내가 업그레이드하려던 pip와 실제로 실행되는 pip가 같은 건지부터 보는 것이다. 그 문자열만으로 오류 원인을 확정하기는 어렵다.

## 일단 어느 pip가 실행되는지부터

```bash
command -v pip3
pip3 --version
python3 -m pip --version
```

`from` 뒤 경로를 보면 된다. 가령 `pip3`는 `~/.local`에 있는 걸 쓰는데 `python3 -m pip`는 `/usr/lib/python3/dist-packages`를 보고 있을 수 있다. 여기에 Python 버전까지 다르면 한쪽을 업데이트하고 계속 다른 쪽을 실행하게 된다.

## 프로젝트에서 쓰는 pip라면

프로젝트 하나 때문에 시스템 pip까지 다 지울 필요는 없었다. 지금 다시 한다면 빈 폴더에서 가상환경을 먼저 만들어 볼 것 같다. 기존에 쓰던 `.venv`가 있으면 그대로 두고 별도 폴더에서 실행하면 된다.

```bash
sudo apt update
sudo apt install python3-venv
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip --version
```

마지막에 `.venv/lib/`가 보이면 이 폴더의 pip를 쓰고 있는 것이다. 다 썼으면 `deactivate`로 빠져나오면 된다.

시스템의 `python3-pip` 자체가 망가졌다면 `sudo apt install --reinstall python3-pip`로 다시 설치해 볼 수 있다. `externally-managed-environment`가 뜨는 Ubuntu라면 프로젝트 패키지는 그냥 위 가상환경에 설치하면 된다. [Python Packaging 가상환경 안내](https://packaging.python.org/en/latest/guides/installing-using-pip-and-virtual-environments/)
