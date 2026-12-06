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

#sudo yum install -y nc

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

**Note:
	For High Availability HAProxy EC2 Instance we will be setup two HAProxy setup in two Instance and install keepalived in both Instance.
	In keepalived configuration upate Virtual ip address it is applicable only for Physical hardware Instance 
	In AWS EC2 Instance virtual IP address we can't configure we can acheive through Load balancer Setup ( Network Load Balancer ) no need to setup keepalived in that Instance.

**Keepalieved Service setup:

[root@haproxy-load-balancer-1 ec2-user]# yum install -y keepalived

[root@haproxy-load-balancer-1 ec2-user]#cat <<EOF | sudo tee -a /etc/keepalived/keepalived.conf
global_defs {
    router_id HAPROXY_MASTER
}

vrrp_script chk_haproxy {
    script "pidof haproxy"
    interval 2
    weight 2
}

vrrp_instance VI_1 {
    state MASTER
    interface eth0
    virtual_router_id 51
    priority 101
    advert_int 1

    authentication {
        auth_type PASS
        auth_pass MySecretPass
    }

    virtual_ipaddress {
        10.0.1.100/24
    }

    track_script {
        chk_haproxy
    }
}
EOF


[root@haproxy-load-balancer-1 ec2-user]#sudo systemctl enable keepalived

[root@haproxy-load-balancer-1 ec2-user]#sudo systemctl restart keepalived

[root@haproxy-load-balancer-1 ec2-user]#sudo systemctl status keepalived

**Note:  Second EC2 Instance for HAProxy 

[root@haproxy-load-balancer-2 ec2-user]#cat <<EOF | sudo tee -a /etc/keepalived/keepalived.conf
global_defs {
    router_id HAPROXY_BACKUP
}

vrrp_script chk_haproxy {
    script "pidof haproxy"
    interval 2
    weight 2
}

vrrp_instance VI_1 {
    state BACKUP
    interface eth0
    virtual_router_id 51
    priority 100
    advert_int 1

    authentication {
        auth_type PASS
        auth_pass MySecretPass
    }

    virtual_ipaddress {
        10.0.1.100/24
    }

    track_script {
        chk_haproxy
    }
}
EOF

[root@haproxy-load-balancer-2 ec2-user]#sudo systemctl enable keepalived

[root@haproxy-load-balancer-2 ec2-user]#sudo systemctl restart keepalived

[root@haproxy-load-balancer-2 ec2-user]#sudo systemctl status keepalived 