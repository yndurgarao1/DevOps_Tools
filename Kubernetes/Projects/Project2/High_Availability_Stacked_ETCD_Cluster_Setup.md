**High Availability Cluster Setup with Stacked ETCD Cluster

Resources Needed in AWS 
	3 - Master Nodes
	3 - Worker Nodes
	1 - HAProxy EC2 Instance 

====
Security Group for HAProxy EC2 Instance:
	6443 --> Kubernetes API 

====
**HAProxy EC2 Instance 

#yum update -y 

#sudo yum install haproxy -y  ==> Install haproxy on Linux system

#vi /etc/haproxy/haproxy.cfg

Add below details in the configuration file 

	frontend kubernetes_api
		bind *:6443
		mode tcp
		option tcplog
		default_backend k8s_masters

	backend k8s_masters
		mode tcp
		option tcplog
		balance roundrobin
		server master1 <master-node-1-private-ip-address>:6443 check
		server master2 <master-node-2-private-ip-address>:6443 check
		server master3 <master-node-3-private-ip-address>:6443 check

#sudo systemctl restart haproxy

#sudo systemctl enable haproxy

#sudo systemctl status haproxy

#nc -vz <master-node-private-ip-address> 6443  ==> to check connectivity 

====
**Master Nodes EC2 Instance:
---
Install pre-requisite for cluster setup in 3 EC2 InstanceS

Initiate kubeadm only in one master node and add master node token in other EC2 master nodes for high availability master nodes 

Command:
#sudo kubeadm init --control-plane-endpoint "LOAD_BALANCER_DNS:LOAD_BALANCER_PORT" --upload-certs

or

#kubeadm init --control-plane-end-point <ha-proxy-private-ip-address>:6443 --upload-certs
