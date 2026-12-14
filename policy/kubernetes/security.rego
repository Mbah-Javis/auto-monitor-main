package main

import rego.v1

deny contains msg if {
    input.kind == "Deployment"
    some container in input.spec.template.spec.containers
    endswith(container.image, ":latest")
    msg := sprintf(
        "Deployment %s uses a mutable latest image tag",
        [input.metadata.name]
    )
}

deny contains msg if {
    input.kind == "Deployment"
    some container in input.spec.template.spec.containers
    object.get(
        object.get(container, "securityContext", {}),
        "privileged",
        false
    ) == true
    msg := sprintf(
        "Deployment %s contains a privileged container",
        [input.metadata.name]
    )
}
