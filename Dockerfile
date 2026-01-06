FROM pytorch/torchserve:latest-gpu

USER root

WORKDIR /home/model-server

ENV TEMP=/tmp
ENV TMPDIR=/tmp
ENV TMP=/tmp

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Create directories
RUN mkdir -p /home/model-server/model-store

# Copy handler and config
COPY handler.py /home/model-server/
COPY config.properties /home/model-server/

# Set permissions
RUN chown -R model-server:model-server /home/model-server
USER model-server

EXPOSE 8080 8081 8082

# Model archive will be created at runtime via entrypoint
COPY entrypoint.sh /home/model-server/
USER root
RUN chmod +x /home/model-server/entrypoint.sh
USER model-server

ENTRYPOINT ["/home/model-server/entrypoint.sh"]
