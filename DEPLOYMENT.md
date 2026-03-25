# GitHub Actions Deployment Guide

This guide explains how to set up automated deployment to your VPS using GitHub Actions.

## Overview

The project includes two GitHub Actions workflows:

1. **Test Workflow** (`.github/workflows/test.yml`)
   - Runs on feature branches and pull requests
   - Executes tests and code quality checks
   - Ensures code quality before merging

2. **Deploy Workflow** (`.github/workflows/deploy.yml`)
   - Runs on `main`/`master` branch pushes
   - Automatically deploys to production VPS
   - Can be manually triggered

## Prerequisites

- GitHub repository with your code
- Production VPS already set up with Bagisto
- SSH access to your VPS
- Git installed on VPS with repository cloned to `/opt/bagisto`

## Setup Steps

### 1. Generate SSH Key Pair (On Your Local Machine)

```bash
# Generate a new SSH key for GitHub Actions
ssh-keygen -t ed25519 -C "github-actions@yourdomain.com" -f ~/.ssh/github_actions_deploy

# This creates:
# - Private key: ~/.ssh/github_actions_deploy
# - Public key: ~/.ssh/github_actions_deploy.pub
```

### 2. Add Public Key to VPS

```bash
# Copy the public key
cat ~/.ssh/github_actions_deploy.pub

# SSH into your VPS
ssh your_user@your_server_ip

# Add the public key to authorized_keys
echo "PUBLIC_KEY_CONTENT_HERE" >> ~/.ssh/authorized_keys

# Set correct permissions
chmod 600 ~/.ssh/authorized_keys
chmod 700 ~/.ssh

# Test the connection from your local machine
ssh -i ~/.ssh/github_actions_deploy your_user@your_server_ip
```

### 3. Configure GitHub Secrets

Go to your GitHub repository → Settings → Secrets and variables → Actions → New repository secret

Add these secrets:

| Secret Name | Description | Example Value |
|-------------|-------------|---------------|
| `SSH_PRIVATE_KEY` | Private SSH key content | Content of `~/.ssh/github_actions_deploy` |
| `SERVER_HOST` | VPS IP address or hostname | `123.45.67.89` or `server.example.com` |
| `SERVER_USER` | SSH username on VPS | `ubuntu` or `deploy` |
| `PROJECT_DIR` | Project directory on VPS | `/opt/bagisto` |
| `APP_URL` | Production application URL | `https://yourdomain.com` |

**How to get SSH_PRIVATE_KEY content:**

```bash
# Display the private key content
cat ~/.ssh/github_actions_deploy

# Copy everything from -----BEGIN to -----END including the headers
```

### 4. Setup Git on VPS

```bash
# SSH into your VPS
ssh your_user@your_server_ip

# Navigate to project directory
cd /opt/bagisto

# Configure Git (if not already done)
git config --global user.name "GitHub Actions"
git config --global user.email "actions@github.com"

# Set up Git credentials for your repository
# Option 1: Using SSH (recommended)
git remote set-url origin git@github.com:your-username/your-repo.git

# Option 2: Using HTTPS with token
git config credential.helper store
# Then perform a git pull and enter your GitHub username and Personal Access Token

# Test git pull
git pull origin main
```

### 5. Make Deploy Script Executable

```bash
# On your VPS
cd /opt/bagisto
chmod +x deploy.sh
```

### 6. Test Deployment Script Manually

```bash
# On your VPS, test the deployment script
cd /opt/bagisto
./deploy.sh

# Check for any errors
# Fix any issues before enabling automated deployment
```

## How It Works

### Automated Deployment Flow

1. **Developer pushes to main branch** → Triggers GitHub Actions
2. **GitHub Actions connects to VPS** via SSH using the private key
3. **Pulls latest code** from the repository
4. **Runs deploy.sh** which:
   - Creates database backup
   - Pulls latest code changes
   - Updates Composer dependencies
   - Runs database migrations
   - Clears and rebuilds caches
   - Restarts services
   - Performs health check
5. **Verifies deployment** by checking HTTP response
6. **Notifies success/failure** in GitHub Actions log

### Deploy Script Steps (`deploy.sh`)

The `deploy.sh` script performs these actions:

1. ✅ **Backup** - Creates database and files backup
2. ✅ **Pull Code** - Fetches latest changes from Git
3. ✅ **Dependencies** - Updates Composer packages
4. ✅ **Migrations** - Runs database migrations (with rollback on failure)
5. ✅ **Cache** - Clears and rebuilds all caches
6. ✅ **Optimize** - Optimizes autoloader and configs
7. ✅ **Permissions** - Sets correct file permissions
8. ✅ **Restart** - Restarts PHP and Nginx containers
9. ✅ **Health Check** - Verifies deployment success
10. ✅ **Cleanup** - Removes old backups (>7 days)

## Manual Deployment Trigger

You can manually trigger a deployment from GitHub:

1. Go to your repository on GitHub
2. Click **Actions** tab
3. Select **Deploy to Production** workflow
4. Click **Run workflow**
5. Select branch and click **Run workflow**

## Monitoring Deployments

### View GitHub Actions Logs

1. Go to your repository → **Actions** tab
2. Click on the latest workflow run
3. View detailed logs for each step

### View Server Deployment Logs

```bash
# SSH into your VPS
ssh your_user@your_server_ip

# View deployment log
cat /opt/bagisto/deployment.log

# View Docker container logs
cd /opt/bagisto
docker-compose -f docker-compose.prod.yml logs -f
```

## Rollback in Case of Failed Deployment

If a deployment fails, the script automatically rolls back database changes. For manual rollback:

```bash
# SSH into your VPS
ssh your_user@your_server_ip
cd /opt/bagisto

# List available backups
ls -lh backups/

# Restore database from backup
docker-compose -f docker-compose.prod.yml exec -T mysql mysql \
  -u ${DB_USERNAME} \
  -p${DB_PASSWORD} \
  ${DB_DATABASE} < backups/db_backup_YYYYMMDD_HHMMSS.sql

# Restore files if needed
tar -xzf backups/files_backup_YYYYMMDD_HHMMSS.tar.gz -C src/storage/app/

# Restart services
docker-compose -f docker-compose.prod.yml restart
```

## Best Practices

### 1. Test Before Deploying to Main

```bash
# Create a feature branch
git checkout -b feature/my-feature

# Make changes and commit
git add .
git commit -m "Add new feature"

# Push to GitHub (triggers test workflow)
git push origin feature/my-feature

# Create Pull Request and wait for tests to pass
# Merge to main only after tests pass
```

### 2. Use Staging Environment

Consider setting up a staging environment:

```yaml
# .github/workflows/deploy-staging.yml
on:
  push:
    branches:
      - develop

# Deploy to staging server first
# Test thoroughly before merging to main
```

### 3. Monitor After Deployment

```bash
# Check application status
curl -I https://yourdomain.com

# Monitor error logs
docker-compose -f docker-compose.prod.yml logs -f --tail=100

# Monitor server resources
htop
docker stats
```

### 4. Set Up Notifications

Configure GitHub Actions to send notifications:

- **Slack**: Use `slack-send` action
- **Email**: Use `action-send-mail` action
- **Discord**: Use `discord-webhook` action

Example Slack notification:

```yaml
- name: Notify Slack
  if: always()
  uses: 8398a7/action-slack@v3
  with:
    status: ${{ job.status }}
    text: 'Deployment to production'
    webhook_url: ${{ secrets.SLACK_WEBHOOK }}
```

## Troubleshooting

### SSH Connection Failed

```bash
# Verify SSH key is correct
ssh -i ~/.ssh/github_actions_deploy your_user@your_server_ip

# Check authorized_keys on server
cat ~/.ssh/authorized_keys

# Check SSH service is running
sudo systemctl status ssh
```

### Git Pull Failed

```bash
# On VPS, check Git status
cd /opt/bagisto
git status

# Reset any local changes
git reset --hard
git pull origin main
```

### Migration Failed

```bash
# Check migration status
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan migrate:status

# Check database connection
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan tinker
# >>> DB::connection()->getPdo();
```

### Deployment Script Permissions

```bash
# Make sure script is executable
chmod +x /opt/bagisto/deploy.sh

# Check script ownership
ls -l /opt/bagisto/deploy.sh

# Should be owned by your user, not root
```

## Security Considerations

1. **Never commit secrets** to the repository
2. **Use SSH keys** instead of passwords
3. **Limit SSH key permissions** to deployment only
4. **Rotate SSH keys** regularly
5. **Monitor deployment logs** for suspicious activity
6. **Use branch protection** to prevent direct pushes to main
7. **Require pull request reviews** before merging
8. **Enable 2FA** on GitHub account

## Additional Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [SSH Agent Action](https://github.com/webfactory/ssh-agent)
- [Deploy to VPS Guide](https://github.com/appleboy/ssh-action)

## Support

If you encounter issues:

1. Check GitHub Actions logs
2. Check VPS deployment logs (`/opt/bagisto/deployment.log`)
3. Verify all secrets are correctly configured
4. Test SSH connection manually
5. Run deploy script manually on VPS

---

**Remember**: Always test deployments on a staging environment before deploying to production!
