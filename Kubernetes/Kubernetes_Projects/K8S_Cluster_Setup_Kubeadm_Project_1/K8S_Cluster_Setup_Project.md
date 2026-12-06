**Project Details: Kubernetes Cluster Setup 
	Master Node  : 	1
	Worker Nodes : 	3

====
**Resources Needed in AWS 
	VPC ( Virtual Private Cloud )
	Internet Gateway
	Subnet
	Routing Table
	Security Group
	EC2 Instance 

====
**Ports to be opened for Master Node:
	6443 		--> Kubernetes API Server
	10250		-->	kubelet API 
	10257		--> Kube-Controller Manager
	10259 		--> Kube-Scheduler
	2379-2380 	--> ETCD Server CLient API
	
**Ports to be opened for Worker Nodes:
	10250		--> kubelet API
	10256		--> Kube-Proxy
	30000-32767 --> Node Port Service

====
**Pre-Requisic for EC2 Instance:
	Minimum: 2 vCPU, 2 GB RAM
	
====
*****************************************************************************************************************************
**Common Steps to Perform in both Master Node and Worker Nodes:
	
swapoff -a

dnf install -y iproute-tc

modprobe overlay
modprobe br_netfilter 

cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.ipv4.ip_forward                 = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF

sysctl --system
setenforce 0  

sed -i 's/^SELINUX=enforcing$/SELINUX=permissive/' /etc/selinux/config

KUBERNETES_VERSION=v1.35
cat <<EOF | tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/$KUBERNETES_VERSION/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/$KUBERNETES_VERSION/rpm/repodata/repomd.xml.key
EOF


CRI_Version=v1.35
cat <<EOF | tee /etc/yum.repos.d/cri-o.repo
[cri-o]
name=CRI-O
baseurl=https://download.opensuse.org/repositories/isv:/cri-o:/stable:/$CRI_Version/rpm/
enabled=1
gpgcheck=1
gpgkey=https://download.opensuse.org/repositories/isv:/cri-o:/stable:/$CRI_Version/rpm/repodata/repomd.xml.key
EOF

dnf install -y cri-o kubelet kubeadm kubectl
systemctl enable --now crio
systemctl enable --now kubelet 
systemctl start cri-o kubelet 

***************************************************************************************************************************************
====
**Below Command need to execute in Master Node 
kubeadm init --pod-network-cidr=10.244.0.0/16
export KUBECONFIG=/etc/kubernetes/admin.conf 
echo "export KUBECONFIG=/etc/kubernetes/admin.conf" >> .bash_profile 
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.30.2/manifests/calico.yaml 


====
**Below Command need to execute in Worker Nodes:
kubeadm join 20.30.20.13:6443 --token z8h83v.vnl9mrus15p395uy --discovery-token-ca-cert-hash sha256:b3ad8fefa1077d8eb6bf78493e326f16d7c7b66065d6fee6fdaba23d740281bd

====
**Below Command need to be executed in master node 
kubectl get nodes --output wide 
kubectl get pods -A  







