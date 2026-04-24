from diagrams import Cluster, Diagram, Edge
from diagrams.gcp.compute import ComputeEngine, Run
from diagrams.gcp.devtools import ContainerRegistry
from diagrams.gcp.network import Armor, LoadBalancing
from diagrams.gcp.operations import Logging, Monitoring
from diagrams.gcp.security import KMS
from diagrams.gcp.storage import GCS
from diagrams.onprem.ci import Jenkins
from diagrams.saas.chat import Slack
from diagrams.onprem.database import MongoDB

with Diagram("sync-service GCP Architecture", filename="diagrams/architecture", show=False, direction="LR"):
    slack = Slack("Slack alerts")

    with Cluster("External"):
        internet = LoadBalancing("Internet / Users")
        jenkins = Jenkins("Jenkins\n(GCE VM)")

    with Cluster("GCP Project"):
        armor = Armor("Cloud Armor\n(WAF + DDoS)")
        lb = LoadBalancing("HTTPS Load Balancer\n(Global)")

        with Cluster("VPC - sync-vpc"):
            with Cluster("Cloud Run (private)"):
                cr_qa = Run("sync-service\n(qa)")
                cr_staging = Run("sync-service\n(staging)")
                cr_prod = Run("sync-service\n(prod)")

            with Cluster("Compute Engine (private)"):
                mongo = ComputeEngine("MongoDB VM\n(Docker)")
                mongo_db = MongoDB("MongoDB 7\n(auth enabled)")

        registry = ContainerRegistry("Artifact Registry\n(Docker)")
        secrets = KMS("Secret Manager\n(MONGO_URI, API keys)")
        tfstate = GCS("GCS Bucket\n(Terraform state)")
        monitoring = Monitoring("Cloud Monitoring\n+ Alerting")
        logging = Logging("Cloud Logging\n+ Ops Agent")

    internet >> armor >> lb >> cr_prod

    jenkins >> registry
    jenkins >> Edge(label="gcloud run deploy") >> cr_qa
    jenkins >> Edge(label="gcloud run deploy") >> cr_staging
    jenkins >> Edge(label="gcloud run deploy") >> cr_prod
    jenkins >> slack

    cr_prod >> Edge(style="dashed", label="fetch secrets") >> secrets
    cr_prod >> Edge(label="private VPC") >> mongo
    cr_qa >> secrets
    cr_qa >> mongo
    mongo >> mongo_db

    cr_prod >> logging
    cr_prod >> monitoring
    mongo >> Edge(style="dashed", label="Ops Agent") >> monitoring
    mongo >> Edge(style="dashed") >> logging
    monitoring >> slack
