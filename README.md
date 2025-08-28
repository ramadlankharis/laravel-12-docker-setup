# Laravel Reverb v2 - Docker Setup

This documentation explains how to set up and run the Laravel Reverb v2 application using Docker.

## Prerequisites

- Docker installed on your system
- Docker Compose installed on your system
- Git (optional, for cloning the repository)

## Project Structure

The Docker setup consists of the following services:

1. **PHP Application (app)**: PHP 8.2 container running the Laravel application
2. **Nginx (nginx)**: Web server running on port 8000
3. **Reverb WebSocket Server (reverb)**: WebSocket server running on port 8080

## Getting Started

### 1. Clone the Repository (if you haven't already)

```bash
git clone <repository-url>
cd laravel-reverb-v2
```

### 2. Initialize the Docker Environment

```bash
# Make the Docker helper script executable
chmod +x docker.sh

# Initialize the application (first time setup)
./docker.sh init
```

This will:
- Copy the Docker environment file (.env.docker) to .env
- Start the Docker containers
- Install Composer dependencies
- Generate application key
- Cache configuration and routes
- Create necessary directories
- Set appropriate permissions

### 3. Start the Docker Containers

If you've already initialized and just need to start the containers:

```bash
./docker.sh up
```

### 4. Access the Application

- Web Application: http://localhost:8000
- Reverb WebSocket Server: http://localhost:8080

## Available Commands

The `docker.sh` script provides various commands to manage your Docker environment:

```bash
./docker.sh {command}
```

Available commands:

| Command | Description |
|---------|-------------|
| `up` | Start the Docker containers |
| `down` | Stop the Docker containers |
| `build` | Build the Docker containers |
| `logs` | View container logs |
| `init` | Initialize the application (first time setup) |
| `bash` | Access bash shell in the PHP application container |
| `reverb` | Access bash shell in the Reverb WebSocket server container |
| `restart` | Restart all containers (stop and start) |
| `check-ports` | Check if required ports are available |
| `fix-permissions` | Fix storage directory permissions |

## Connecting to External Database

This Docker setup is configured to connect to an external PostgreSQL database. The database connection is configured in the `.env.docker` file:

```
DB_CONNECTION=pgsql
DB_HOST=host.docker.internal
DB_PORT=5432
DB_DATABASE=db_queue_react
DB_USERNAME=ehsan
DB_PASSWORD=qwer1234
```

The `host.docker.internal` DNS name resolves to your host machine's IP address, allowing the containerized application to connect to services running on your host machine.

If your database is on a different server, replace `host.docker.internal` with the actual IP address of your database server.

## Penjelasan Mengenai File `.env.docker`

File `.env.docker` adalah file konfigurasi khusus untuk lingkungan Docker. Berikut adalah penjelasan cara kerjanya:

1. **Tujuan File `.env.docker`**:
   - File ini berisi semua konfigurasi lingkungan yang diperlukan oleh aplikasi Laravel saat berjalan di dalam container Docker.
   - File ini disesuaikan khusus untuk bekerja dengan infrastruktur Docker, seperti penggunaan `host.docker.internal` untuk koneksi database.

2. **Bagaimana Cara Kerjanya**:
   - Saat Anda menjalankan perintah `./docker.sh init`, file `.env.docker` akan disalin menjadi file `.env` di dalam proyek.
   - File `.env` inilah yang akan digunakan oleh aplikasi Laravel saat berjalan.
   - Anda tidak perlu membuat file `.env` secara manual karena proses ini otomatis dilakukan oleh script `docker.sh`.

3. **Kustomisasi**:
   - Jika Anda perlu mengubah konfigurasi, Anda sebaiknya mengedit file `.env.docker`, bukan file `.env`.
   - Setelah mengedit `.env.docker`, jalankan kembali `./docker.sh init` atau salin manual file tersebut ke `.env`.

4. **Perbedaan dengan .env Biasa**:
   - File `.env.docker` memiliki konfigurasi yang sudah disesuaikan untuk lingkungan Docker.
   - Beberapa perbedaan utama:
     - `DB_HOST=host.docker.internal` yang memungkinkan koneksi ke database di luar container
     - `REVERB_HOST="0.0.0.0"` yang memungkinkan Reverb menerima koneksi dari luar container
     - Konfigurasi port yang disesuaikan dengan mapping port di Docker

Dengan pendekatan ini, Anda tidak perlu membuat file `.env` secara manual. Script Docker akan menangani pembuatan file `.env` dari template `.env.docker` yang telah disediakan.

## Troubleshooting

### Port Conflicts

If you encounter port conflicts (e.g., port 8000 or 8080 is already in use), you can:

1. Check which ports are in use:
   ```bash
   ./docker.sh check-ports
   ```

2. Edit the `compose.yaml` file to use different ports:
   ```yaml
   # For Nginx
   ports:
     - "8001:80"  # Change 8000 to another available port
   
   # For Reverb WebSocket
   ports:
     - "8081:8080"  # Change 8080 to another available port
   ```

3. Update the `.env.docker` file to reflect the new ports:
   ```
   APP_URL=http://localhost:8001
   REVERB_PORT=8081
   ```

### Storage Directory Permissions

If you encounter errors related to file permissions or missing directories:

```bash
./docker.sh fix-permissions
```

This will create all necessary storage directories and set the correct permissions.

### Database Connection Issues

If you're having trouble connecting to your external database:

1. Ensure your database is running and accessible from your host machine
2. Check the database credentials in the `.env.docker` file
3. Verify that your database server allows connections from your Docker container

## Rebuilding the Docker Environment

If you need to completely rebuild your Docker environment:

```bash
./docker.sh down
./docker.sh build
./docker.sh up
```

## Customizing the Configuration

### PHP Configuration

To customize PHP settings, edit the `docker/php/local.ini` file.

### Nginx Configuration

To customize Nginx settings, edit the `nginx/default.conf` file.

### Environment Variables

To customize environment variables, edit the `.env.docker` file.

## Advanced Usage

### Running Laravel Artisan Commands

```bash
./docker.sh bash
# Then inside the container:
php artisan <command>
```

### Installing Additional Dependencies

```bash
./docker.sh bash
# Then inside the container:
composer require <package-name>
```

### Running NPM Commands

```bash
./docker.sh bash
# Then inside the container:
npm install
npm run dev
```

## Contributing

Please follow the project's coding standards and submit pull requests for any changes.

## Mempublikasikan ke Git dengan Aman

Untuk mempublikasikan proyek ini ke Git dengan aman tanpa membocorkan informasi sensitif dari file `.env.docker`, ikuti langkah-langkah berikut:

### 1. Buat File `.env.docker.example`

Buat salinan dari file `.env.docker` yang tidak berisi informasi sensitif:

```bash
cp .env.docker .env.docker.example
```

Kemudian edit file `.env.docker.example` untuk menghapus atau mengganti nilai-nilai sensitif:

```
DB_CONNECTION=pgsql
DB_HOST=host.docker.internal
DB_PORT=5432
DB_DATABASE=nama_database
DB_USERNAME=username_database
DB_PASSWORD=password_database
```

### 2. Tambahkan `.env.docker` ke `.gitignore`

Edit file `.gitignore` dan tambahkan `.env.docker` untuk memastikan file tersebut tidak masuk ke repositori Git:

```bash
echo ".env.docker" >> .gitignore
```

Pastikan file `.gitignore` sudah berisi entri-entri berikut:

```
/node_modules
/public/build
/public/hot
/public/storage
/storage/*.key
/vendor
.env
.env.backup
.env.production
.env.docker
.phpunit.result.cache
Homestead.json
Homestead.yaml
auth.json
npm-debug.log
yarn-error.log
```

### 3. Commit File `.env.docker.example` ke Git

```bash
git add .env.docker.example
git commit -m "Add Docker environment example file"
```

### 4. Petunjuk untuk Kolaborator

Tambahkan instruksi berikut ke README agar kolaborator tahu cara menyiapkan lingkungan:

1. Clone repositori
2. Salin `.env.docker.example` menjadi `.env.docker`
3. Sesuaikan nilai-nilai di `.env.docker` dengan pengaturan lokal mereka
4. Jalankan `./docker.sh init`

Dengan pendekatan ini, informasi sensitif di `.env.docker` Anda tidak akan dipublikasikan ke Git, tetapi kolaborator tetap memiliki template yang diperlukan untuk menyiapkan lingkungan mereka sendiri.

### 5. Memeriksa Apakah File Sensitif Sudah Terlindungi

Sebelum melakukan push ke Git, pastikan file sensitif tidak akan termasuk:

```bash
git status
```

Pastikan `.env.docker` tidak muncul di daftar file yang akan di-commit.

## License

[Your license information here]
