# Jenkins seeded with a weak local admin via Configuration-as-Code.
# Setup wizard is skipped so the login page is live immediately.
FROM jenkins/jenkins:lts-jdk17

# Install the JCasC plugin (and its deps) at build time.
RUN jenkins-plugin-cli --plugins configuration-as-code

# JCasC config: local admin 'admin' / 'Welcome1', signup disabled.
COPY casc.yaml /var/jenkins_conf/casc.yaml

ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false"
ENV CASC_JENKINS_CONFIG=/var/jenkins_conf/casc.yaml
