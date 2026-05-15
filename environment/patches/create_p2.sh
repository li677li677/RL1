#!/bin/bash
# Prompt 2: Create @Url annotation files

# Create Url.java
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

# Create UrlValidator.java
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

echo "Files created"