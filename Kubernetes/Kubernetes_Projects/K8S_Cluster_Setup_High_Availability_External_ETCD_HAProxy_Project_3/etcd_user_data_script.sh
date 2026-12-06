#!/bin/bash
yum update -y 
URL=https://github.com/etcd-io/etcd/releases/download/v3.7.3/etcd-v3.7.3-linux-amd64.tar.gz
curl -L -O $URL
tar xvzf etcd-v3.7.3-linux-amd64.tar.gz
cd etcd-v3.7.3-linux-amd64/
mv etcd etcdctl etcdutl /usr/bin/
cfssl_url=https://github.com/cloudflare/cfssl/releases/download/v1.7.1/cfssl_1.7.1_linux_amd64
cfssljson_url=https://github.com/cloudflare/cfssl/releases/download/v1.7.1/cfssljson_1.7.1_linux_amd64
curl -L -O $cfssl_url
curl -L -O $cfssljson_url
mv cfssl_1.7.1_linux_amd64 cfssl
mv cfssljson_1.7.1_linux_amd64 cfssljson
chmod +x cfssl cfssljson
mv cfssl cfssljson /usr/bin/
*************************************************