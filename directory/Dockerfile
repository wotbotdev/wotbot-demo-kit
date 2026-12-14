FROM python:3.12-slim@sha256:5b5fe805d367f8f5a359ded6ab2652b7f9a206453ee6ee789c0045ba6ec15016

COPY directory/requirements.txt /opt/wotbot-demo-kit/requirements.txt
RUN pip install --no-cache-dir -r /opt/wotbot-demo-kit/requirements.txt
EXPOSE 9000

COPY directory/wot_directory.py /opt/wotbot-demo-kit/wot_directory.py
COPY directory/manifest_directory.py /opt/wotbot-demo-kit/manifest_directory.py

WORKDIR /opt/wotbot-demo-kit
ENV PYTHONPATH=/opt/wotbot-demo-kit

COPY LICENSE NOTICE.md THIRD_PARTY_NOTICES.md /usr/share/doc/wotbot-demo-kit/
COPY licenses/ /usr/share/doc/wotbot-demo-kit/licenses/

ENTRYPOINT ["python", "-m", "uvicorn", "manifest_directory:create_app", "--factory", "--host", "0.0.0.0", "--port", "9000"]
CMD []
