# ---- مرحله‌ی ساخت: کامپایل و ساخت jar اجرایی با Maven ----
FROM maven:3.9-eclipse-temurin-17 AS build

# (اختیاری) آدرس آینه‌ی Maven؛ برای وقتی که از داخل Docker به repo.maven.apache.org دسترسی نیست
# مثال: docker build --build-arg MAVEN_MIRROR=https://maven.aliyun.com/repository/public -t library-system .
ARG MAVEN_MIRROR=""

WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mkdir -p /root/.m2 && \
    if [ -n "$MAVEN_MIRROR" ]; then \
      echo "<settings><mirrors><mirror><id>custom-mirror</id><mirrorOf>*</mirrorOf><url>$MAVEN_MIRROR</url></mirror></mirrors></settings>" > /root/.m2/settings.xml; \
    fi && \
    mvn -B -q clean package -DskipTests

# ---- مرحله‌ی اجرا: فقط JRE و jar ----
FROM eclipse-temurin:17-jre
COPY --from=build /build/target/library-system.jar /app/library-system.jar

# فایل پایگاه داده (library.db) نسبت به پوشه‌ی جاری ساخته می‌شود؛ این پوشه برای ماندگاری داده Volume است
WORKDIR /data
VOLUME /data

EXPOSE 8080
ENTRYPOINT ["java", "-Dfile.encoding=UTF-8", "-jar", "/app/library-system.jar"]
# پورت پیش‌فرض (آرگومان برنامه)
CMD ["8080"]
