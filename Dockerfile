# Menggunakan Windows Server Core sebagai base image
FROM mcr.microsoft.com/windows/servercore:ltsc2022

# Mengatur shell default ke PowerShell agar lebih mudah menjalankan perintah Windows
SHELL ["powershell", "-Command", "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue';"]

# 1. Install Chocolatey (Package Manager seperti apt)
RUN Set-ExecutionPolicy Bypass -Scope Process -Force; \
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; \
    iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# 2. Install Firefox, VNC Server (TightVNC), Git, dan Node.js (untuk noVNC/websockify)
RUN choco install -y firefox tightvnc git nodejs openssl

# 3. Setup noVNC (Karena Windows tidak punya websockify native seperti Linux)
WORKDIR C:\
RUN git clone https://github.com/novnc/noVNC.git ; \
    git clone https://github.com/novnc/websockify.git C:\noVNC\utils\websockify

# 4. Ekspos port VNC (5900) dan Web (6080)
EXPOSE 5900
EXPOSE 6080

# 5. Script untuk menjalankan VNC Server dan Websockify
# Catatan: Windows Container tidak memiliki GUI desktop penuh (Explorer), 
# namun aplikasi seperti Firefox tetap bisa berjalan di sesi VNC.
CMD powershell -Command " \
    Start-Process 'C:\Program Files\TightVNC\tvnserver.exe' -ArgumentList '-run' -PassThru; \
    & 'C:\noVNC\utils\launch.sh' --vnc localhost:5900 --listen 6080"
