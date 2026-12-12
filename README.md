# Sample configurations for OTel Demo Service Backends

A collection of different backends that I've configured to utilise the OTel Demo, all deployable via Terraform. The services referenced in these Terraform deployments are from the [OTel Store Demo Service](https://opentelemetry.io/docs/demo/architecture/), and should be able to be applied out of the box without adjustment of the underlying Helm charts.

## Running the Terraform deployments

To run a single backend configuration, change into the relevant folder and initialise the environment with `terrafrom init`, followed by `terraform apply`. If you run this from the root of the repository, all the subfolders will be incorporated and deployed together and cause an error if you do not have each environment available.