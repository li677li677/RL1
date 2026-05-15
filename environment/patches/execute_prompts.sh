#!/bin/bash
set -e

PATCHES_DIR="/tmp/patches"
mkdir -p $PATCHES_DIR

# Function to commit changes for a prompt
commit_changes() {
    local prompt_num=$1
    local git add -A
    git -C /app commit -m "Prompt $prompt_num changes"
}

echo "=== Starting Prompt Execution ==="

# --- PROMPT 1: Fix DateUtil.startOfTodDayTime ---
echo "Executing Prompt 1..."
git -C /app checkout -- .
sed -i '/public static Date startOfTodDayTime(Date date)/,/return calendar.getTime()/{s/Calendar calendar = Calendar.getInstance();/Calendar calendar = Calendar.getInstance();\n        calendar.setTime(date);/}' /app/framework/src/main/java/cn/lili/common/utils/DateUtil.java
git -C /app diff > $PATCHES_DIR/p1_DeepSeek-V3.1-Terminus.patch
git -C /app checkout -- .
echo "Prompt 1 done"

# --- PROMPT 2: Create @Url annotation ---
echo "Executing Prompt 2..."
git -C /app checkout -- .
cat > /app/framework/src/main/java/cn/lili/common/validation/Url.java << 'JAVAEOF'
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
JAVAEOF

cat > /app/framework/src/main/java/cn/lili/common/validation/impl/UrlValidator.java << 'JAVAEOF'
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
JAVAEOF
git -C /app diff > $PATCHES_DIR/p2_DeepSeek-V3.1-Terminus.patch
git -C /app checkout -- .
echo "Prompt 2 done"

# --- PROMPT 3: Update mobile regex ---
echo "Executing Prompt 3..."
git -C /app checkout -- .
sed -i 's/^    public static final String MOBILE = .*/public static final String MOBILE = "^0?(13[0-9]|14[0-9]|15[0-9]|16[0-9]|17[0-9]|18[0-9]|19[0-9])[0-9]{8}$";/' /app/framework/src/main/java/cn/lili/common/utils/RegularUtil.java
git -C /app diff > $PATCHES_DIR/p3_DeepSeek-V3.1-Terminus.patch
git -C /app checkout -- .
echo "Prompt 3 done"

# --- PROMPT 5: SnowFlake null check ---
echo "Executing Prompt 5..."
git -C /app checkout -- .
sed -i 's/public static long getId() {/public static long getId() { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java
sed -i 's/public static String getIdStr() {/public static String getIdStr() { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java
sed -i 's/public static String createStr(String prefix) {/public static String createStr(String prefix) { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java
git -C /app diff > $PATCHES_DIR/p5_DeepSeek-V3.1-Terminus.patch
git -C /app checkout -- .
echo "Prompt 5 done"

# --- PROMPT 8: Fix BeanUtil typo ---
echo "Executing Prompt 8..."
git -C /app checkout -- .
sed -i 's/getFiledName/getFieldName/g' /app/framework/src/main/java/cn/lili/common/utils/BeanUtil.java
sed -i '/Field\[\] superFields = o.getClass().getSuperclass().getDeclaredFields();/s/.*/        Field[] superFields = o.getClass().getSuperclass() != null ? o.getClass().getSuperclass().getDeclaredFields() : new Field[0];/' /app/framework/src/main/java/cn/lili/common/utils/BeanUtil.java
git -C /app diff > $PATCHES_DIR/p8_DeepSeek-V3.1-Terminus.patch
git -C /app checkout -- .
echo "Prompt 8 done"

# --- PROMPT 10: CurrencyUtil.sub edge case ---
echo "Executing Prompt 10..."
git -C /app checkout -- .
sed -i '/public static Double sub(double... params) {/a\        if (params.length < 2) { throw new IllegalArgumentException("减法运算至少需要两个参数"); }' /app/framework/src/main/java/cn/lili/common/utils/CurrencyUtil.java
git -C /app diff > $PATCHES_DIR/p10_DeepSeek-V3.1-Terminus.patch
git -C /app checkout -- .
echo "Prompt 10 done"

echo "=== All Prompts Executed ==="
ls -la $PATCHES_DIR/