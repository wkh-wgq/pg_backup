FROM alpine:3.20

# 安装依赖
RUN apk add --no-cache postgresql-client curl vim bash gzip unzip tzdata \
 && cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime

# 下载并安装 ossutil v2
RUN curl -o /tmp/ossutil-2.1.2-linux-amd64.zip https://gosspublic.alicdn.com/ossutil/v2/2.1.2/ossutil-2.1.2-linux-amd64.zip \
 && unzip /tmp/ossutil-2.1.2-linux-amd64.zip -d /tmp \
 && mv /tmp/ossutil-2.1.2-linux-amd64/ossutil /usr/local/bin/ossutil \
 && chmod +x /usr/local/bin/ossutil \
 && rm -rf /tmp/ossutil-2.1.2-linux-amd64.zip /tmp/ossutil-2.1.2-linux-amd64

# 复制备份脚本
COPY backup.sh /scripts/backup.sh
RUN chmod +x /scripts/backup.sh

# 添加定时任务：每天凌晨 3 点执行备份
RUN echo "0 3 * * * /scripts/backup.sh >> /var/log/cron.log 2>&1" > /etc/crontabs/root

CMD ["crond", "-f", "-L", "/var/log/cron.log"]
