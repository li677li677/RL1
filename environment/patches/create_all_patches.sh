#!/bin/bash
set -e

echo "=== Creating all patch files for DeepSeek-V3.1-Terminus ==="

# --- PROMPT 1: Fix DateUtil.startOfTodDayTime ---
docker run --name p1-container -d lilishop:latest tail -f /dev/null
docker exec p1-container bash -c "sed -i '/public static Date startOfTodDayTime(Date date)/,/return calendar.getTime()/{s/Calendar calendar = Calendar.getInstance();/Calendar calendar = Calendar.getInstance();\n        calendar.setTime(date);/}' /app/framework/src/main/java/cn/lili/common/utils/DateUtil.java"
docker exec p1-container git -C /app diff > /tmp/p1_DeepSeek-V3.1-Terminus.patch
docker rm -f p1-container
echo "P1 done: $(stat -c%s /tmp/p1_DeepSeek-V3.1-Terminus.patch) bytes"

# --- PROMPT 2: Create @Url annotation ---
docker run --name p2-container -d lilishop:latest tail -f /dev/null
docker exec p2-container bash -c 'cat > /app/framework/src/main/java/cn/lili/common/validation/Url.java << "JAVAEOF"
package cn.lili.common.validation;

import cn.lili.common.validation.impl.UrlValidator;
import jakarta.validation.Constraint;
import jakarta.validation.Payload;
import java.lang.annotation.Documented;
import java.lang.annotation.Retention;
import java.lang.annotation.Target;
import static java.lang.annotation.ElementType.*;
import static java.lang.annotation.RetentionPolicy.RUNTIME;

@Target({METHOD, FIELD, ANNOTATION_TYPE, CONSTRUCTOR, PARAMETER})
@Retention(RUNTIME)
@Documented
@Constraint(validatedBy = {UrlValidator.class})
public @interface Url {
    String regexp() default "^(https?://)?([\\w-]+\\.)+[\\w-]+(/[\\w-./?%&=]*)?$";
    String message() default "URL格式不正确";
    Class<?>[] groups() default {};
    Class<? extends Payload>[] payload() default {};
}
JAVAEOF'
docker exec p2-container bash -c 'cat > /app/framework/src/main/java/cn/lili/common/validation/impl/UrlValidator.java << "JAVAEOF"
package cn.lili.common.validation.impl;

import cn.lili.common.validation.Url;
import jakarta.validation.ConstraintValidator;
import jakarta.validation.ConstraintValidatorContext;
import java.util.regex.Pattern;

public class UrlValidator implements ConstraintValidator<Url, String> {
    private Pattern pattern;
    @Override
    public void initialize(Url constraintAnnotation) {
        pattern = Pattern.compile(constraintAnnotation.regexp());
    }
    @Override
    public boolean isValid(String value, ConstraintValidatorContext context) {
        if (value == null || value.isEmpty()) {
            return true;
        }
        return pattern.matcher(value).matches();
    }
}
JAVAEOF'
docker exec p2-container git -C /app diff > /tmp/p2_DeepSeek-V3.1-Terminus.patch
docker rm -f p2-container
echo "P2 done: $(stat -c%s /tmp/p2_DeepSeek-V3.1-Terminus.patch) bytes"

# --- PROMPT 3: Update mobile regex ---
docker run --name p3-container -d lilishop:latest tail -f /dev/null
docker exec p3-container bash -c "sed -i 's/^    public static final String MOBILE = .*/public static final String MOBILE = \"^0?(13[0-9]|14[0-9]|15[0-9]|16[0-9]|17[0-9]|18[0-9]|19[0-9])[0-9]{8}\$\";/' /app/framework/src/main/java/cn/lili/common/utils/RegularUtil.java"
docker exec p3-container git -C /app diff > /tmp/p3_DeepSeek-V3.1-Terminus.patch
docker rm -f p3-container
echo "P3 done: $(stat -c%s /tmp/p3_DeepSeek-V3.1-Terminus.patch) bytes"

# --- PROMPT 5: SnowFlake null check ---
docker run --name p5-container -d lilishop:latest tail -f /dev/null
docker exec p5-container bash -c "sed -i 's/public static long getId() {/public static long getId() { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java"
docker exec p5-container bash -c "sed -i 's/public static String getIdStr() {/public static String getIdStr() { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java"
docker exec p5-container bash -c "sed -i 's/public static String createStr(String prefix) {/public static String createStr(String prefix) { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java"
docker exec p5-container git -C /app diff > /tmp/p5_DeepSeek-V3.1-Terminus.patch
docker rm -f p5-container
echo "P5 done: $(stat -c%s /tmp/p5_DeepSeek-V3.1-Terminus.patch) bytes"

# --- PROMPT 8: Fix BeanUtil typo ---
docker run --name p8-container -d lilishop:latest tail -f /dev/null
docker exec p8-container bash -c "sed -i 's/getFiledName/getFieldName/g' /app/framework/src/main/java/cn/lili/common/utils/BeanUtil.java"
docker exec p8-container bash -c "sed -i 's/Field\[\] superFields = o.getClass().getSuperclass().getDeclaredFields();/Field[] superFields = o.getClass().getSuperclass() != null ? o.getClass().getSuperclass().getDeclaredFields() : new Field[0];/' /app/framework/src/main/java/cn/lili/common/utils/BeanUtil.java"
docker exec p8-container git -C /app diff > /tmp/p8_DeepSeek-V3.1-Terminus.patch
docker rm -f p8-container
echo "P8 done: $(stat -c%s /tmp/p8_DeepSeek-V3.1-Terminus.patch) bytes"

# --- PROMPT 10: CurrencyUtil.sub edge case ---
docker run --name p10-container -d lilishop:latest tail -f /dev/null
docker exec p10-container bash -c "sed -i '/public static Double sub(double... params) {/a\        if (params.length < 2) { throw new IllegalArgumentException(\"减法运算至少需要两个参数\"); }' /app/framework/src/main/java/cn/lili/common/utils/CurrencyUtil.java"
docker exec p10-container git -C /app diff > /tmp/p10_DeepSeek-V3.1-Terminus.patch
docker rm -f p10-container
echo "P10 done: $(stat -c%s /tmp/p10_DeepSeek-V3.1-Terminus.patch) bytes"

echo "=== All prompts done ==="
ls -la /tmp/*.patch