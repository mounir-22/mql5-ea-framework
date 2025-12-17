# Contributing to MQL5 EA Framework

Thank you for considering contributing to this project! We welcome contributions from the community.

## How to Contribute

### Reporting Bugs

If you find a bug, please create an issue with:
- A clear description of the problem
- Steps to reproduce
- Expected vs actual behavior
- MQL5 build version and broker information
- Screenshots or logs if applicable

### Suggesting Enhancements

Enhancement suggestions are welcome! Please include:
- Clear description of the proposed feature
- Use case and benefits
- Possible implementation approach

### Pull Requests

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes following the coding standards below
4. Test thoroughly on demo account
5. Commit with clear messages (`git commit -m 'Add amazing feature'`)
6. Push to your fork (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## Coding Standards

### MQL5 Style Guide

- **Classes**: PascalCase (e.g., `CTradeManager`)
- **Methods**: camelCase (e.g., `calculateLotSize`)
- **Member variables**: m_ prefix (e.g., `m_riskPercentage`)
- **Constants**: UPPER_CASE (e.g., `MAX_RETRIES`)
- **Always use**: `#property strict`

### Documentation

- Document all public methods and classes
- Include parameter descriptions
- Add usage examples for complex functionality

### Testing

- Test all changes on demo account
- Run backtests for strategy modifications
- Include test results in PR description

## Code Review Process

All submissions require review before merging. We check for:
- Code quality and style compliance
- Test coverage
- Documentation completeness
- Performance impact

## Questions?

Feel free to open an issue for any questions about contributing.

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
