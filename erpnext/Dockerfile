# ERPNext Docker Image
FROM python:3.11-slim-bullseye

# Set environment variables
ENV PYTHONUNBUFFERED=1
ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies
RUN apt-get update \
    && apt-get install --no-install-recommends -y \
        # Essential packages
        curl \
        git \
        vim \
        wget \
        # Node.js for assets
        nodejs \
        npm \
        # wkhtmltopdf dependencies
        wkhtmltopdf \
        fonts-cantarell \
        xfonts-75dpi \
        xfonts-base \
        # MariaDB client
        default-mysql-client \
        # Redis tools
        redis-tools \
        # Build tools for Python packages
        build-essential \
        pkg-config \
        default-libmysqlclient-dev \
        # Additional dependencies
        libssl-dev \
        libffi-dev \
        libjpeg-dev \
        zlib1g-dev \
        libpq-dev \
        libxml2-dev \
        libxslt1-dev \
        libldap2-dev \
        libsasl2-dev \
        libtiff5-dev \
        tcl8.6-dev \
        tk8.6-dev \
        python3-tk \
        libcairo2-dev \
        libpango1.0-dev \
        libgdk-pixbuf2.0-dev \
        shared-mime-info \
        netcat \
    && rm -rf /var/lib/apt/lists/*

# Create frappe user
RUN useradd -ms /bin/bash -u 1000 frappe \
    && usermod -aG sudo frappe \
    && echo 'frappe ALL=(ALL) NOPASSWD: ALL' >> /etc/sudoers

# Install bench
RUN pip install --no-cache-dir frappe-bench

# Switch to frappe user and set working directory
USER frappe
WORKDIR /home/frappe

# Create bench directory and initialize
RUN mkdir frappe-bench
WORKDIR /home/frappe/frappe-bench

# Copy ERPNext source code to a temporary location
COPY --chown=frappe:frappe . /home/frappe/erpnext_source

# Copy startup script
COPY --chown=frappe:frappe docker-entrypoint.sh /home/frappe/docker-entrypoint.sh
USER root
RUN chmod +x /home/frappe/docker-entrypoint.sh
USER frappe

# Create sites directory
RUN mkdir -p sites

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD curl -f http://localhost:8000 || exit 1

# Default command
ENTRYPOINT ["/home/frappe/docker-entrypoint.sh"]
CMD ["start"]