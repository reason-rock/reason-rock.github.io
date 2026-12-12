---
title: "파이썬 from: can't read /var/mail/ 에러"
date: 2023-11-28 22:53:11 +9:00
categories: [Linux]
tags: [Python, ROS, pygame]
---

파이썬으로 ROS 퍼블리셔 짜는 중에

`from: can't read /var/mail/pygame`

에러가 발생했다.

설마 ros에 joy 패키지가 있으니 pygame은 호환이 안되는게 아닌가? 라는 불길한 생각이 들며 슬퍼졌다.

하지만 해답은 다행히, 그리고 허무하게도

에러 메세지를 보니 인터프리터를 잘못 잡은 것 같아

코드 제일 위에 Shebang으로

`#!/usr/bin/env python` 

인터프리터를 지정해 주니 정상적으로 동작했다.

그런데 생각해보니 조이스틱 값을 읽어오겠다는데 웬 메일...?

```python
from pygame import joystick
```

이걸 쉘에서 읽으면 맨 앞의 `from`을 명령어로 알아듣는다. 그러니 pygame을 다시 깔아봐야 소용이 없다.

파일 이름이 joy_test.py라면 같은 폴더에서 아래 두 가지를 비교해 보면 된다. 실행 권한은 있다고 가정하고,

```bash
python3 joy_test.py
./joy_test.py
```

위에 건 되는데 아래 것만 같은 에러가 뜬다면 첫 줄을 확인해 보자. Python 3로 돌릴 거면 `#!/usr/bin/env python3`를 파일 맨 처음에 넣는다. 앞에 빈 줄도 없이.

참고로 `sh joy_test.py`로 실행하면 첫 줄에 뭘 써놨든 쉘로 돌리겠다는 얘기다.
