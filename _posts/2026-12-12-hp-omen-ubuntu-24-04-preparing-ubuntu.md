---
title: 'HP OMEN 16·17에서 Ubuntu 24.04.4 설치 오류 해결 (Preparing Ubuntu)'
date: 2026-12-12 00:00:00 +09:00
categories: [Linux, Ubuntu]
tags: [우분투, hp omen, 와이파이]
---

HP OMEN 16과 OMEN 17에 Ubuntu 24.04.4 Desktop을 USB로 설치하다가 두 기기 모두 **Preparing Ubuntu** 단계에서 막히는 문제를 경험했다.
처음에는 시간이 없어서 무선랜 쪽 에러라는 것만 확인 후 빠르게 OMEN 16에서 무선랜카드를 직접 빼고 설치했다. 나중에 OMEN 17에서도 같은 증상을 겪었을 때는 뒷판을 열지 않고 해결해 보고 싶어서 설치 로그부터 확인해 보았다.

OMEN 16에 이어 17에서도 생기니 HP OMEN 계열이면 겪게 되는 문제가 아닌가 생각된다.

## OMEN 16 - 무선랜카드 직접 탈거

처음 겪었을 때는 설치를 빨리 끝내고 싶은 마음이 앞섰고, 라이브 환경에서 무선랜 드라이버만 분리하고 설치가 가능하다는 것을 생각하지 못했다. 그래서 OMEN 16의 뒷판을 열고 내장 무선랜카드를 뺐다. 카드를 뺀 상태로 설치 USB에서 다시 부팅하니 **Preparing Ubuntu**를 넘어갔고, Ubuntu 설치를 마칠 수 있었다.

![OMEN 16 뒷판을 열면 보이는 MediaTek MT7922 무선랜카드](/assets/img/omen/omen-16-wlan.jpg)

무선랜카드를 빼거나 다시 끼울 때는 노트북을 완전히 종료하고 충전기를 뽑은 뒤, 뒷판을 열고 배터리 커넥터부터 분리할 것.

이 방법은 카드가 빠져 있는 동안 내장 Wi-Fi를 쓸 수 없으므로 인터넷 연결 없이 설치를 진행하면 된다. 설치 후 내장 Wi-Fi를 다시 쓰려면 시스템을 종료한 뒤 카드를 다시 장착한다.

## OMEN 17 - 설치 로그 확인

OMEN 17에서도 설치 준비 화면에서 같은 증상이 나왔다. OMEN 16에서는 무선랜카드를 빼고 설치가 됐으니, 이번에는 노트북을 분해하지 않고 설치 중에만 무선 인터페이스를 없앨 수 있는지 알아봤다.

설치 USB에서 **Try Ubuntu(우분투 체험하기)**로 들어가 터미널에서 아래 로그를 확인했다.
```bash
sudo cat /var/log/installer/subiquity-traceback.txt
cat /var/log/installer/ubuntu_bootstrap.log
```

`subiquity-traceback.txt` 끝에 아래 오류가 남아 있었다.

```text
UnicodeDecodeError: 'utf-8' codec can't decode byte 0xec in position 80: invalid continuation byte
```
설치 프로그램의 백엔드인 Subiquity가 네트워크 장치를 검색하는 중에 `probert`가 `pyudev`로 장치 속성을 읽다가 UTF-8 디코딩 오류를 내는 상태인 것 같았다. 설치 화면을 다시 열었을 때는 `ubuntu_bootstrap.log`에 백엔드 상태가 `ApplicationState.ERROR`로 표시되었다.

## Wi-Fi 드라이버 분리 후 우분투 설치

라이브 환경에서 설치 창을 닫고, 내장 Wi-Fi 장치의 PCI 주소를 확인했다.

```bash
ip -br link
lspci -Dnn | grep -aEi 'network controller|ethernet controller'
```

내 OMEN 17에서 `ip -br link`에 나온 무선 인터페이스는 `wlo1`이었다. `lspci`에서는 MediaTek MT7922가 `Network controller`로 표시됐고, 맨 앞에 나온 PCI 주소가 `0000:03:00.0`이었다. 별도로 나온 Realtek `Ethernet controller`는 유선 랜이다. (모델과 구성에 따라 주소와 인터페이스 이름이 달라질 수 있으니 아래 예시의 주소를 그대로 복사하기 전에 본인의 기기에서 주소를 확인할 것)

Wi-Fi 연결을 끊어도 설치 프로그램은 장치 정보를 읽을 수 있다. 그래서 아래처럼 현재 라이브 세션에서 Wi-Fi 장치를 드라이버에서 분리했다. (실행하면 Wi-Fi 연결이 끊긴다)
```bash
wifi_pci='0000:03:00.0'  # 위에서 확인한 Wi-Fi 장치의 PCI 주소
printf '%s\n' "$wifi_pci" | sudo tee "/sys/bus/pci/devices/$wifi_pci/driver/unbind"
ip -br link
```

`ip -br link`에서 무선 인터페이스가 사라졌는지 확인했다.
여기서 살짝 헤맸는데, 재부팅을 하니 다시 인터페이스가 잡히는 것이 반복되었다.
결과적으로 아래 명령을 통해 **재부팅하지 않고** 설치 프로그램의 백엔드를 다시 시작할 수 있었다.
```bash
sudo snap restart ubuntu-desktop-bootstrap
```

바탕화면에서 **Install Ubuntu**를 다시 실행하고 인터넷 연결 없이 진행하니 **Preparing Ubuntu**를 넘어 설치를 마칠 수 있었다. 드라이버 분리는 현재 라이브 세션에만 적용되므로, 설치를 마치고 재부팅하면 드라이버가 다시 장치에 연결된다.

## 결론) 하드웨어와 소프트웨어 중 편한 방법 선택

OMEN 16에서는 무선랜카드를 직접 뺐고, 17에서는 드라이버만 분리했는데 둘 다 **Preparing Ubuntu**를 넘어갔다.

나는 처음에 이 방법을 몰라서 뒷판까지 뜯었는데, 본인이 터미널에서 명령어 치는 것보다 노트북 뜯는 게 더 편하면 그냥 무선랜카드를 잠시 빼고 설치해도 된다. 각자 자신 있는 방법으로 진행하면 된다.
