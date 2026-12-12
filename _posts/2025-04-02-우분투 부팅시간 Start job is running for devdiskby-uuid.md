---
title: 우분투 부팅시간 Start job is running for /dev/disk/by-uuid/
date:  2025-04-02 12:53:11 +9:00
categories: [Linux, Ubuntu]
tags: [듀얼부팅, 우분투, 윈도우, fstab]
---

듀얼부팅 상태에서 윈도우를 재설치하고, 우분투가 잡히지 않는 문제를 해결하였으나 하나의 문제가 더 있었다.
우분투 선택시 부팅 시간이 너무나 길다는 것이었다. 부팅과정을 지켜보니 `Start job is running for /dev/disk/by-uuid/…`에서 1분 30초를 대기하느라 그렇게 된 것이었다.

파티션을 잡지 못하는 것 같았는데, 아무래도 윈도우 재설치시 파티션 구성이 바뀌고 예전 UUID는 설정에 남아 있었던 것 같다. [앞선 듀얼부팅 복구 기록]({% post_url 2025-03-31-듀얼부팅 환경에서 윈도우 재설치 이슈 %})

## 어느 파티션을 기다리는 건지

일단 부팅 화면에 나온 UUID를 적어두고, 들어가고 나서 지금 디스크와 `/etc/fstab`을 비교해보면 된다.

```bash
lsblk -f
findmnt --fstab --output SOURCE,TARGET,FSTYPE,OPTIONS
journalctl -b --no-pager | grep -Ei 'timed out waiting|dependency failed|/dev/disk/by-uuid'
```

`lsblk -f`에 해당 UUID가 없으면 `findmnt --fstab`에서 어느 경로를 마운트하려고 기다렸는지 본다. 새 파티션을 같은 자리에 계속 쓸 거라면 줄을 지우기 전에 새 UUID를 확인하고 바꿔준다. 특히 `/`, `/boot`, `/boot/efi`나 swap은 뭔지 확인하기 전까지 건드리지 않는 게 좋다. [util-linux findmnt 매뉴얼](https://github.com/util-linux/util-linux/blob/master/misc-utils/findmnt.8.adoc)

## 그래서 안 쓰는 항목만 주석처리

내 경우에는 `/etc/fstab`에서 더 이상 안 쓰는 파티션을 찾는 줄만 주석처리했다. 같은 방법으로 고쳐본다면 먼저 백업해두고, 저장한 뒤 마지막 명령에서 에러가 없는지 확인한다. 에러가 난 채로 재부팅하지 말고 수정하거나 백업을 돌려놓으면 된다.

```bash
sudo cp -a /etc/fstab "/etc/fstab.bak.$(date +%Y%m%d-%H%M%S)"
sudoedit /etc/fstab
sudo findmnt --verify --verbose
```

당시에는 해당 줄을 주석처리하고 `sudo update-initramfs -u`로 initram을 업데이트 시키니 부팅이 20초 이내로 정상화되었다.

다시 같은 일이 생기면 일단 `fstab`부터 고쳐보고, 재부팅 후 아래처럼 실제 대기 시간이 줄었는지 확인하면 될 것 같다.

```bash
systemd-analyze time
journalctl -b --no-pager | grep -Ei 'timed out waiting|dependency failed|/dev/disk/by-uuid'
```

가끔 꽂아서 쓰는 디스크라면 항목을 통째로 빼기 전에 `nofail`이나 `x-systemd.device-timeout=` 옵션도 참고할 만하다. [systemd 마운트 옵션 문서](https://www.freedesktop.org/software/systemd/man/latest/systemd.mount.html#x-systemd.device-timeout=)
