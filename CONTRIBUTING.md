# Contributing to Linux Developer Setup

Thank you for considering contributing to this project! 🎉

## How to Contribute

### 1. Reporting Bugs

If you find a bug, please open an issue with:
- Clear description of the problem
- Steps to reproduce
- Expected vs actual behavior
- System information (Ubuntu version, hardware)
- Relevant logs or error messages

### 2. Suggesting Features

Feature requests are welcome! Please include:
- Clear description of the feature
- Use case and benefits
- Any implementation ideas

### 3. Submitting Pull Requests

1. **Fork the repository**
   ```bash
   git clone https://github.com/rohansx/linux-developer-setup.git
   cd linux-developer-setup
   ```

2. **Create a branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**
   - Follow existing code style
   - Test your changes thoroughly
   - Update documentation if needed

4. **Commit your changes**
   ```bash
   git add .
   git commit -m "feat: add your feature description"
   ```

   Use conventional commits:
   - `feat:` - New feature
   - `fix:` - Bug fix
   - `docs:` - Documentation changes
   - `refactor:` - Code refactoring
   - `test:` - Adding tests
   - `chore:` - Maintenance tasks

5. **Push and create PR**
   ```bash
   git push origin feature/your-feature-name
   ```
   Then open a Pull Request on GitHub.

## Development Guidelines

### Shell Scripts

- Use `#!/bin/bash` shebang
- Include error handling (`set -e`)
- Add comments for complex logic
- Test on Ubuntu 22.04 and 24.04
- Check with shellcheck: `shellcheck script.sh`

### Documentation

- Use clear, concise language
- Include code examples
- Add troubleshooting sections
- Keep formatting consistent

### Testing

Before submitting:
```bash
# Test the main script
sudo bash ultimate_ubuntu_setup.sh

# Verify no errors
echo $?  # Should be 0

# Test on fresh Ubuntu VM if possible
```

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers
- Focus on constructive feedback
- Help others learn

## Questions?

Open an issue or discussion if you need help!

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for making Linux development better! 🚀
