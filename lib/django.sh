#!/bin/bash

# create a basic django project
create_django() {
    name="$1"
    base="$2"
    dir="$base/$name"

    if [ -d "$dir" ]; then
        echo "error: '$dir' already exists"
        return 1
    fi

    mkdir -p "$dir"
    cd "$dir" || return 1

    python3 -m venv venv
    
    source venv/bin/activate
    
    pip install pillow
        
        cat > Dockerfile <<'EOF'
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
EOF
	# create requirements.txt
        cat > requirements.txt <<'EOF'
Django>5.2,<5.3
psycopg2-binary
python-decouple
EOF

    cat > docker-compose.yml <<'EOF'
services:
  db:
    image: postgres:16
    container_name: ${name}_db
    volumes:
      - postgres_data:/var/lib/postgresql/data
    environment:
      - POSTGRES_DB=mydb
      - POSTGRES_USER=myuser
      - POSTGRES_PASSWORD=mypassword

  backend:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: ${name}_backend
    volumes:
      - ./core:/app
    ports:
      - "8000:8000"
    command: python3 manage.py runserver 0.0.0.0:8000
    environment:
      - SECRET_KEY=test
      - DEBUG=True
      - POSTGRES_DB=mydb
      - POSTGRES_USER=myuser
      - POSTGRES_PASSWORD=mypassword
      - POSTGRES_HOST=db

volumes:
  postgres_data:
EOF

        cat > .gitignore <<'EOF'
venv/
__pycache__/
*.pyc
db.sqlite3
.env
media/
staticfiles/
EOF

    git init -q
    git branch -M main

    echo "created '$dir' with venv, Dockerfile, docker-compose.yml, requirements.txt"
}

