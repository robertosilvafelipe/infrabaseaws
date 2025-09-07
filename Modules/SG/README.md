# Módulo Security Group (AWS)

Cria **um Security Group** e permite declarar regras de forma:
- **conveniente** (toggles): SSH por CIDRs, HTTP, ICMP;
- **genérica**: listas de regras extras para ingress e egress com IPv4, IPv6, SG-source e Prefix Lists.

## Uso básico (exemplo)
```hcl
module "sg_web_a" {
  source  = "./MODULES/security_group"
  vpc_id  = module.vpc_a.vpc_id
  name_prefix = "tf-lab-a-web"

  allow_ssh_from_cidrs = ["200.200.200.200/32"]
  allow_http           = true
  allow_icmp           = true
}