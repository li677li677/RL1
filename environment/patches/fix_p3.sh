#!/bin/bash
git -C /app checkout -- .
sed -i '17s/.*/    private static final Pattern MOBILE = Pattern.compile("^0?(13[0-9]|14[0-9]|15[0-9]|16[0-9]|17[0-9]|18[0-9]|19[0-9])[0-9]{8}$");/' /app/framework/src/main/java/cn/lili/common/utils/RegularUtil.java
git -C /app diff > /tmp/patches/p3_m1_DeepSeek-V3.1-Terminus.patch
echo "P3 done: $(wc -c < /tmp/patches/p3_m1_DeepSeek-V3.1-Terminus.patch) bytes"