# Prompt 1: Fix DateUtil.startOfTodDayTime(Date date) - add calendar.setTime(date)
docker run --name r-p1 -d lilishop:latest tail -f /dev/null
docker exec r-p1 bash -c "sed -i '/public static Date startOfTodDayTime(Date date)/,/return calendar.getTime()/{s/Calendar calendar = Calendar.getInstance();/Calendar calendar = Calendar.getInstance();\n        calendar.setTime(date);/}' /app/framework/src/main/java/cn/lili/common/utils/DateUtil.java"
docker exec r-p1 git -C /app diff | Out-File -FilePath "d:\RL-Scaling\environment\patches\p1.patch" -Encoding UTF8
docker rm -f r-p1
Write-Output "Prompt 1 done"

# Prompt 2: Add @Url validation annotation
docker run --name r-p2 -d lilishop:latest tail -f /dev/null
docker exec r-p2 bash -c "cat > /app/framework/src/main/java/cn/lili/common/validation/Url.java << 'EOF'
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
    String regexp() default \"^(https?://)?([\\\\w-]+\\\\.)+[\\\\w-]+(/[\\\\w-./?%&=]*)?$\";
    String message() default \"URL格式不正确\";
    Class<?>[] groups() default {};
    Class<? extends Payload>[] payload() default {};
}
EOF"
docker exec r-p2 bash -c "cat > /app/framework/src/main/java/cn/lili/common/validation/impl/UrlValidator.java << 'EOF'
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
EOF"
docker exec r-p2 git -C /app diff | Out-File -FilePath "d:\RL-Scaling\environment\patches\p2.patch" -Encoding UTF8
docker rm -f r-p2
Write-Output "Prompt 2 done"

# Prompt 3: Update mobile regex in RegularUtil
docker run --name r-p3 -d lilishop:latest tail -f /dev/null
docker exec r-p3 bash -c "sed -i 's/\"^1\[3|4|5|8\]\[0-9\]\\\\\\\\d{8}\$\"/\"^0?(13[0-9]|14[0-9]|15[0-9]|16[0-9]|17[0-9]|18[0-9]|19[0-9])[0-9]{8}\$\"/' /app/framework/src/main/java/cn/lili/common/utils/RegularUtil.java"
docker exec r-p3 git -C /app diff | Out-File -FilePath "d:\RL-Scaling\environment\patches\p3.patch" -Encoding UTF8
docker rm -f r-p3
Write-Output "Prompt 3 done"

# Prompt 5: Add null check for SnowFlake
docker run --name r-p5 -d lilishop:latest tail -f /dev/null
docker exec r-p5 bash -c "sed -i 's/public static long getId() {/public static long getId() { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java"
docker exec r-p5 bash -c "sed -i 's/public static String getIdStr() {/public static String getIdStr() { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java"
docker exec r-p5 bash -c "sed -i 's/public static String createStr(String prefix) {/public static String createStr(String prefix) { if (snowflake == null) { initialize(0L, 0L); }/' /app/framework/src/main/java/cn/lili/common/utils/SnowFlake.java"
docker exec r-p5 git -C /app diff | Out-File -FilePath "d:\RL-Scaling\environment\patches\p5.patch" -Encoding UTF8
docker rm -f r-p5
Write-Output "Prompt 5 done"

# Prompt 8: Fix BeanUtil.getFiledName typo
docker run --name r-p8 -d lilishop:latest tail -f /dev/null
docker exec r-p8 bash -c "sed -i 's/getFiledName/getFieldName/g' /app/framework/src/main/java/cn/lili/common/utils/BeanUtil.java"
docker exec r-p8 bash -c "sed -i '/Field\[\] superFields = o.getClass().getSuperclass().getDeclaredFields();/s/.*/        Field[] superFields = o.getClass().getSuperclass() != null ? o.getClass().getSuperclass().getDeclaredFields() : new Field[0];/' /app/framework/src/main/java/cn/lili/common/utils/BeanUtil.java"
docker exec r-p8 git -C /app diff | Out-File -FilePath "d:\RL-Scaling\environment\patches\p8.patch" -Encoding UTF8
docker rm -f r-p8
Write-Output "Prompt 8 done"

# Prompt 10: Fix CurrencyUtil.sub edge case
docker run --name r-p10 -d lilishop:latest tail -f /dev/null
docker exec r-p10 bash -c "sed -i '/public static Double sub(double... params) {/a\        if (params.length < 2) { throw new IllegalArgumentException(\"减法运算至少需要两个参数\"); }' /app/framework/src/main/java/cn/lili/common/utils/CurrencyUtil.java"
docker exec r-p10 git -C /app diff | Out-File -FilePath "d:\RL-Scaling\environment\patches\p10.patch" -Encoding UTF8
docker rm -f r-p10
Write-Output "Prompt 10 done"

Write-Output "All prompts executed"