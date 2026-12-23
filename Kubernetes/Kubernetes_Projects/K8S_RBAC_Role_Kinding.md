EC2 Instance 1: Existing machine with Kubernetes administrator access.
EC2 Instance 2: New Linux machine where you want to test access.
ServiceAccount: admin-service-account
Namespace: default

The second EC2 instance needs access to the Kubernetes API server, valid credentials, and a trusted CA certificate.

Step 1: Verify resources on EC2 Instance 1

Run:

kubectl get sa admin-service-account -n default
kubectl get role admin-role -n default
kubectl get rolebinding admin-rolebinding -n default

Verify the binding:

kubectl describe rolebinding admin-rolebinding -n default
Step 2: Generate a ServiceAccount token

On EC2 Instance 1:

kubectl create token admin-service-account \
  -n default \
  --duration=1h

This requests a token valid for one hour. The API server determines the actual expiration.

For a test, save the token securely:

umask 077
 
kubectl create token admin-service-account \
  -n default \
  --duration=1h > /tmp/admin-token

Important: Do not share this token publicly.

Step 3: Get Kubernetes API server information

On EC2 Instance 1:

kubectl config view --minify \
  -o jsonpath='{.clusters[0].cluster.server}'

Example:

https://10.0.1.10:6443

Use your actual API server address, not this example.

Export the CA certificate

If your existing kubeconfig contains the CA certificate, run:

kubectl config view --minify --flatten \
  -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' \
  | base64 -d > /tmp/ca.crt

This extracts the cluster CA certificate.

If your kubeconfig uses a system-trusted certificate or a different CA configuration, obtain the appropriate CA certificate from your cluster administrator.

Step 4: Transfer credentials to EC2 Instance 2

Securely transfer these files:

/tmp/admin-token
/tmp/ca.crt
 

Use an approved encrypted transfer method, such as SCP over SSH.

On EC2 Instance 2, store them in a protected directory:

mkdir -p ~/.kube
chmod 700 ~/.kube

For the commands below, place the transferred files at:

~/.kube/admin-token
~/.kube/ca.crt

Protect the token:

chmod 600 ~/.kube/admin-token
Step 5: Configure kubectl on EC2 Instance 2

First, verify kubectl is installed:

kubectl version --client

Create a separate kubeconfig file:

export KUBECONFIG="$HOME/.kube/admin-test-config"

Set permissions for newly created files:

umask 077

Configure the cluster:

kubectl config set-cluster my-cluster \
  --server=https://10.0.1.10:6443 \
  --certificate-authority="$HOME/.kube/ca.crt" \
  --embed-certs=true

Replace https://10.0.1.10:6443 with your actual API server address.

Configure ServiceAccount authentication:

kubectl config set-credentials admin-service-account \
  --token="$(cat ~/.kube/admin-token)"

Create a context:

kubectl config set-context admin-context \
  --cluster=my-cluster \
  --user=admin-service-account \
  --namespace=default

Activate it:

kubectl config use-context admin-context

Secure the kubeconfig:

chmod 600 "$KUBECONFIG"

Your second EC2 instance is now configured to authenticate using the ServiceAccount token.

Step 6: Verify permissions from EC2 Instance 2

These are the most important commands.

Check authentication
kubectl auth whoami

Expected username:

system:serviceaccount:default:admin-service-account
Check full namespace permissions
kubectl auth can-i '*' '*' -n default

Expected:

yes
Check individual permissions
kubectl auth can-i create pods -n default
kubectl auth can-i delete pods -n default
kubectl auth can-i create deployments -n default
kubectl auth can-i delete deployments -n default

Expected output for each:

yes
List all granted permissions
kubectl auth can-i --list -n default

These commands evaluate the permissions of the identity authenticated by your kubeconfig.

Step 7: Test actual kubectl access

Run:

kubectl get pods -n default

Then:

kubectl get deployments -n default

If these commands succeed, your second EC2 instance can access Kubernetes using the configured ServiceAccount.

Verify cluster-level restrictions
kubectl auth can-i list nodes

Expected:

no