from pathlib import Path
from jwcrypto import jwk

BASE_DIR = Path(__file__).resolve().parent
CERT_DIR = BASE_DIR / "certificates"

CERT_DIR.mkdir(exist_ok=True)

# Generate RSA key pair
key = jwk.JWK.generate(
    kty="RSA",
    size=2048
)

# Save private key
with open(CERT_DIR / "private.pem", "wb") as f:
    f.write(
        key.export_to_pem(
            private_key=True,
            password=None
        )
    )

# Save public key
with open(CERT_DIR / "public.pem", "wb") as f:
    f.write(
        key.export_to_pem(
            private_key=False
        )
    )

print("RSA keys generated successfully!")
print("Private:", CERT_DIR / "private.pem")
print("Public:", CERT_DIR / "public.pem")