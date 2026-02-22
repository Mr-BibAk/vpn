FROM eclipse-temurin:17-jdk-jammy

ENV ANDROID_HOME=/opt/android-sdk
ENV PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/build-tools/34.0.0

RUN apt-get update && apt-get install -y --no-install-recommends \
    wget unzip ca-certificates \
  && rm -rf /var/lib/apt/lists/*

RUN mkdir -p $ANDROID_HOME/cmdline-tools \
  && wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -O /tmp/cmdline.zip \
  && unzip -q /tmp/cmdline.zip -d $ANDROID_HOME/cmdline-tools \
  && mv $ANDROID_HOME/cmdline-tools/cmdline-tools $ANDROID_HOME/cmdline-tools/latest \
  && rm -f /tmp/cmdline.zip

RUN yes | sdkmanager --licenses >/dev/null
RUN sdkmanager \
    "platform-tools" \
    "platforms;android-34" \
    "build-tools;34.0.0"

# نصب gradle داخل ایمیج
RUN wget -q https://services.gradle.org/distributions/gradle-8.7-bin.zip -O /tmp/gradle.zip \
  && unzip -q /tmp/gradle.zip -d /opt \
  && ln -sf /opt/gradle-8.7/bin/gradle /usr/local/bin/gradle \
  && rm -f /tmp/gradle.zip

WORKDIR /src
COPY . /src

# بیلد APK
RUN gradle --no-daemon :app:assembleDebug

CMD ["bash", "-lc", "ls -la app/build/outputs/apk/debug/ && echo DONE"]
