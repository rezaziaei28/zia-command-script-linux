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
    touch requirements.txt

    echo "created '$dir' with venv, Dockerfile, requirements.txt"
}
