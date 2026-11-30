# Jlp04 Homebrew

## How do I install packages?

`brew install jlp04/homebrew/<package>`

You can also run `brew tap jlp04/homebrew` and then install by name.
If a formula and a cask share a name, use `brew install --cask` to select the cask.

Or, in a `brew bundle` `Brewfile`:

```ruby
tap "jlp04/homebrew"
brew "<formula>"
cask "<cask>"
```

## Documentation

`brew help`, `man brew` or check [Homebrew's documentation](https://docs.brew.sh).
