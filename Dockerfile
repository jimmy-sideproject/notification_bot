# 使用官方 Python 3.11 slim 映像
FROM python:3.11-slim

# 設定工作目錄
WORKDIR /app

# 設定環境變數
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    TZ=Asia/Taipei

# 安裝系統依賴
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# 複製需求文件
COPY requirements.txt .

# 更新构建工具，避免 Python 3.11 slim 基底内旧 pip/setuptools 的已知漏洞
RUN python -m pip install --no-cache-dir --upgrade pip==26.2.2 setuptools==84.1.0

# 安裝 Python 依賴
RUN python -m pip install --no-cache-dir -r requirements.txt

# 複製應用程式代碼
COPY . .

# 創建資料庫目錄
RUN mkdir -p /app/data

# 暴露端口
EXPOSE 5000

# 健康檢查
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/', timeout=5)"

# 啟動應用
CMD ["python", "main.py"]
