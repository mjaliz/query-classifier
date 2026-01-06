from locust import HttpUser, task, between
import random


SAMPLE_QUERIES = [
    "red summer dress",
    "blue denim jeans",
    "black leather jacket",
    "white cotton t-shirt",
    "floral print skirt",
    "casual sneakers",
    "formal business suit",
    "wool winter coat",
    "silk evening gown",
    "vintage striped shirt",
    "high waist pants",
    "cropped hoodie",
    "maxi bohemian dress",
    "slim fit chinos",
    "oversized sweater",
]


class FashionClassifierUser(HttpUser):
    wait_time = between(0.1, 0.5)
    
    @task
    def predict(self):
        query = random.choice(SAMPLE_QUERIES)
        self.client.post(
            "/predictions/fashion-classifier",
            json={"text": query},
            headers={"Content-Type": "application/json"},
        )

    @task(1)
    def health_check(self):
        self.client.get("/ping")
