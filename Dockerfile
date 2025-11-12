FROM apache/airflow:2.10.5
USER root
RUN chown -R airflow:root /opt/airflow
USER airflow
#USER root
COPY scripts/init.sh /
#RUN chmod u+s /init.sh
#RUN chmod 4755 /init.sh
COPY requirements.txt /
RUN pip install --upgrade pip
RUN pip install --no-cache-dir -r /requirements.txt
