FROM python:3.12-slim

RUN useradd --create-home --shell /bin/bash student \
    && mkdir -p /opt/automation-lab \
    && chown student:student /opt/automation-lab

COPY setup.sh grade.sh start-lab.sh /opt/automation-lab/

RUN chmod +x /opt/automation-lab/*.sh \
    && su - student -c 'bash /opt/automation-lab/setup.sh'

USER student
WORKDIR /home/student
ENTRYPOINT ["bash", "/opt/automation-lab/start-lab.sh"]
