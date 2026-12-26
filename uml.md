# Component view
```mermaid
flowchart LR
Ingress --> Coordinator
Coordinator --> Domain
Coordinator --> PolicyPort
Coordinator --> DeliveryPort
SecurityAdapter -. implements .-> PolicyPort
TransportAdapter -. implements .-> DeliveryPort
```
