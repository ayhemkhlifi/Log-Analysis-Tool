# Contributing to ELK Log Analysis System

Thank you for your interest in contributing! This document provides guidelines for contributing to the project.

## 🎯 Ways to Contribute

- **Bug Reports**: Submit detailed bug reports with reproduction steps
- **Feature Requests**: Suggest new features or improvements
- **Code Contributions**: Submit pull requests with bug fixes or new features
- **Documentation**: Improve or expand documentation
- **Testing**: Add or improve test cases
- **Examples**: Contribute example configurations or use cases

## 🚀 Getting Started

### 1. Fork and Clone

```bash
# Fork the repository on GitHub
# Clone your fork
git clone https://github.com/YOUR-USERNAME/elk-log-analysis.git
cd elk-log-analysis
```

### 2. Set Up Development Environment

```bash
# Copy environment file
copy .env.example .env

# Start the stack
docker-compose up -d

# Install Python dependencies for scripts
pip install -r requirements.txt
```

### 3. Create a Branch

```bash
# Create a feature branch
git checkout -b feature/your-feature-name

# Or for bug fixes
git checkout -b bugfix/issue-description
```

## 📝 Code Style Guidelines

### Python Scripts

- Follow **PEP 8** style guide
- Use meaningful variable names
- Add docstrings to functions and classes
- Keep functions small and focused
- Add type hints where appropriate

```python
def generate_log_entry(log_level: str, component: str) -> dict:
    """
    Generate a structured log entry.
    
    Args:
        log_level: The severity level (INFO, WARN, ERROR)
        component: The component name
        
    Returns:
        dict: Structured log entry
    """
    pass
```

### Configuration Files

- **YAML**: Use 2-space indentation
- **JSON**: Use 2-space indentation, validate syntax
- **Bash**: Follow Google Shell Style Guide
- Add comments explaining complex configurations

### Logstash Configurations

```ruby
# Good: Clear, commented configuration
filter {
  # Parse application logs
  if [fields][log_type] == "application" {
    grok {
      match => { "message" => "%{TIMESTAMP_ISO8601:timestamp}" }
    }
  }
}
```

## 🧪 Testing

### Before Submitting

1. **Test your changes locally**
   ```bash
   # Start stack
   docker-compose up -d
   
   # Run verification
   python scripts/verify-ingestion.py
   ```

2. **Test log generation**
   ```bash
   python scripts/generate-logs.py --duration 60
   ```

3. **Check for errors**
   ```bash
   docker-compose logs | grep ERROR
   ```

4. **Validate configurations**
   ```bash
   # Validate Logstash config
   docker-compose exec logstash bin/logstash --config.test_and_exit -f /usr/share/logstash/pipeline/logstash.conf
   
   # Validate JSON files
   cat elasticsearch/templates/logs-template.json | jq .
   ```

### Adding Tests

If adding new Python scripts, include tests:

```python
# tests/test_generate_logs.py
import pytest
from scripts.generate_logs import generate_application_log

def test_generate_application_log():
    log = generate_application_log()
    assert "timestamp" in log
    assert "log_level" in log
    assert log["log_level"] in ["INFO", "WARN", "ERROR"]
```

## 📋 Pull Request Process

### 1. Commit Guidelines

Use clear, descriptive commit messages:

```bash
# Good commit messages
git commit -m "feat: add geo-location enrichment to nginx logs"
git commit -m "fix: resolve memory leak in log generator"
git commit -m "docs: update ML jobs setup guide"

# Commit types:
# feat: New feature
# fix: Bug fix
# docs: Documentation changes
# style: Code style changes (formatting)
# refactor: Code refactoring
# test: Adding or updating tests
# chore: Maintenance tasks
```

### 2. Update Documentation

- Update README.md if adding new features
- Add comments to complex code
- Update relevant guides in `docs/`
- Include configuration examples

### 3. Submit Pull Request

1. Push to your fork
   ```bash
   git push origin feature/your-feature-name
   ```

2. Create Pull Request on GitHub

3. Fill out PR template:
   ```markdown
   ## Description
   Brief description of changes
   
   ## Type of Change
   - [ ] Bug fix
   - [ ] New feature
   - [ ] Documentation update
   - [ ] Performance improvement
   
   ## Testing
   - [ ] Tested locally
   - [ ] All checks passing
   - [ ] Documentation updated
   
   ## Screenshots (if applicable)
   Add screenshots for UI changes
   ```

### 4. Review Process

- Maintainers will review your PR
- Address any feedback or requested changes
- Once approved, your PR will be merged

## 🎨 Contribution Ideas

### Beginner-Friendly

- Add more sample log formats (MongoDB, PostgreSQL, Redis)
- Improve error messages in scripts
- Add more examples to documentation
- Create video tutorials
- Translate documentation

### Intermediate

- Add new ML job configurations
- Create additional Kibana dashboards
- Improve log parsing performance
- Add support for cloud deployment (AWS, Azure, GCP)
- Implement log obfuscation for sensitive data

### Advanced

- Multi-node Elasticsearch cluster configuration
- Advanced security features (authentication, encryption)
- Custom Elasticsearch plugins
- Real-time alerting optimizations
- Integration with external systems (Prometheus, Grafana)

## 📚 Resources

### Documentation

- [Elasticsearch Reference](https://www.elastic.co/guide/en/elasticsearch/reference/current/)
- [Logstash Reference](https://www.elastic.co/guide/en/logstash/current/)
- [Kibana Guide](https://www.elastic.co/guide/en/kibana/current/)
- [Filebeat Reference](https://www.elastic.co/guide/en/beats/filebeat/current/)

### Development Tools

- [Docker Documentation](https://docs.docker.com/)
- [Python Style Guide (PEP 8)](https://pep8.org/)
- [Grok Debugger](https://grokdebug.herokuapp.com/)

## ❓ Questions?

- Open an issue for questions
- Join discussions in GitHub Discussions
- Check existing issues and PRs

## 📜 Code of Conduct

### Our Pledge

We are committed to providing a welcoming and inclusive environment for all contributors.

### Expected Behavior

- Be respectful and inclusive
- Accept constructive criticism gracefully
- Focus on what's best for the project
- Show empathy towards other contributors

### Unacceptable Behavior

- Harassment or discriminatory language
- Personal attacks or trolling
- Publishing others' private information
- Other unprofessional conduct

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

**Thank you for contributing!** 🎉

Your contributions help make this project better for everyone.
