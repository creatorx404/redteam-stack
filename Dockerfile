FROM kalilinux/kali-rolling

# Build-time args (optional)
ARG DEBIAN_FRONTEND=noninteractive

# Base deps needed before the big script runs
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates git curl sudo && \
    rm -rf /var/lib/apt/lists/*

# Copy the bulk installer and run it (installs all 150+ RedTeam-Tools)
COPY setup-redteam.sh /root/setup-redteam.sh
RUN chmod +x /root/setup-redteam.sh && /bin/bash /root/setup-redteam.sh

# Convenience: default shell, PATH incl. go binaries
ENV PATH="/root/go/bin:/opt/redteam-tools/binaries:${PATH}"
WORKDIR /opt/redteam-tools
CMD ["/bin/bash"]
