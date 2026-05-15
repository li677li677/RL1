#!/bin/bash
set -e

echo "=== Creating patches for all prompts ==="

# PROMPT 1
echo "P1..."
git -C /app checkout -- .
sed -i '/public static Date startOfTodDayTime(Date date)/,/return calendar.getTime()/{s/Calendar calendar = Calendar.getInstance();/Calendar calendar = Calendar.getInstance();\n        calendar.setTime(date);/}' /app/framework/src/main/java/cn/lili/common/utils/DateUtil.java
git -C /app diff > /tmp/patches/p1_m1_DeepSeek-V3.1-Terminus.patch
echo "P1 done: $(wc -c < /tmp/patches/p1_m1_DeepSeek-V3.1-Terminus.patch) bytes"

# PROMPT 2
echo "P2..."
git -C /app checkout -- .
cat > /app/framework/src/main/java/cn/lili/common/validation/Url.java << 'ENDFILE'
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
ENDFILE

cat > /app/framework/src/main/java/cn/lili/common/validation/impl/UrlValidator.java << 'ENDFILE'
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
ENDFILE
git -C /app add -A
git -C /app diff --cached > /tmp/patches/p2_m1_DeepSeek-V3.1-Terminus.patch
git -C /app reset HEAD -- .
echo "P2 done: $(wc -c < /tmp/patches/p2_m1_DeepSeek-V3.1-Terminus.patch) bytes"

# PROMPT 3
echo "P3..."
git -C /app checkout -- .
sed -i 's/\^1\[3|4|5|8\]\[0-9\]\\d{8}\$/^0?(13[0-9]|14[0-9]|15[0-9]|16[0-9]|17[0-9]|18[0-9]|19[0-9])[0-9]{8}$/' /app/framework/src/main/java/cn/lili/common/utils/RegularUtil.java
git -C /app diff > /tmp/patches/p3_m1_DeepSeek-V3.1-Terminus.patch
echo "P3 done: $(wc -c < /tmp/patches/p3_m1_DeepSeek-V3.1-Terminus.patch) bytes"

# PROMPT 5
echo "P5..."
git -C /app checkout -- .
sed -i 's/public static long getId() {/public static long getId() { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java
sed -i 's/public static String getIdStr() {/public static String getIdStr() { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java
sed -i 's/public static String createStr(String prefix) {/public static String createStr(String prefix) { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java
git -C /app diff > /tmp/patches/p5_m1_DeepSeek-V3.1-Terminus.patch
echo "P5 done: $(wc -c < /tmp/patches/p5_m1_DeepSeek-V3.1-Terminus.patch) bytes"

# PROMPT 8
echo "P8..."
git -C /app checkout -- .
sed -i 's/getFiledName/getFieldName/g' /app/framework/src/main/java/cn/lili/common/utils/BeanUtil.java
sed -i 's/Field\[\] superFields = o.getClass().getSuperclass().getDeclaredFields();/Field[] superFields = o.getClass().getSuperclass() != null ? o.getClass().getSuperclass().getDeclaredFields() : new Field[0];/' /app/framework/src/main/java/cn/lili/common/utils/BeanUtil.java
git -C /app diff > /tmp/patches/p8_m1_DeepSeek-V3.1-Terminus.patch
echo "P8 done: $(wc -c < /tmp/patches/p8_m1_DeepSeek-V3.1-Terminus.patch) bytes"

# PROMPT 10
echo "P10..."
git -C /app checkout -- .
sed -i '/public static Double sub(double... params) {/a\        if (params.length < 2) { throw new IllegalArgumentException("减法运算至少需要两个参数"); }' /app/framework/src/main/java/cn/lili/common/utils/CurrencyUtil.java
git -C /app diff > /tmp/patches/p10_m1_DeepSeek-V3.1-Terminus.patch
echo "P10 done: $(wc -c < /tmp/patches/p10_m1_DeepSeek-V3.1-Terminus.patch) bytes"

echo "=== All done ==="
ls -la /tmp/patches/