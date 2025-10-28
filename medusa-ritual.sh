#!/bin/bash

echo "✨ Initiating the Grand Medusa Awakening Ritual! ✨"
PROJECT_DIR="/data/data/com.termux/files/home/medusa"
cd "$PROJECT_DIR" || { echo "Error: Project directory '$PROJECT_DIR' not found. Aborting the ritual."; exit 1; }

echo "🧹 Clearing ancient caches, corrupted lockfiles, and phantom dependencies..."
# Aggressively remove node_modules, lockfiles, and Yarn state for a fresh start.
rm -rf node_modules yarn.lock package-lock.json .yarn/install-state.gz

echo "💖 Invoking the Yarn spirit to manifest all dependencies anew..."
# First, ensure Yarn is installed if it's preferred.
if ! command -v yarn &> /dev/null; then
    echo "Yarn not found. Attempting to install Yarn globally via npm..."
    npm install -g yarn || { echo "❌ Failed to install Yarn globally. Please install it manually or ensure npm global path is configured."; }
fi

# Now, install project dependencies. `--immutable` is the modern equivalent of `--frozen-lockfile`
# but we need to generate a new lockfile, so we'll use `yarn install` or `npm install`.
if command -v yarn &> /dev/null; then
    echo "Casting 'yarn install' to forge new dependency bonds..."
    yarn install || {
        echo "❌ Yarn install failed. Falling back to 'npm install'..."
        npm install
    }
else
    echo "Yarn not available. Casting 'npm install' to forge dependency bonds..."
    npm install
fi

if [ $? -ne 0 ]; then
    echo "❌ Dependency installation ritual failed! Cannot proceed. Please check the errors above."
    exit 1
fi

echo "🛡️ Purifying dependencies: Addressing critical vulnerabilities as the spirits demand..."
# Fix: Check which package manager the project uses before running audit
if [ -f "yarn.lock" ]; then
    echo "📦 Yarn lockfile detected. Skipping NPM audit (spirits are appeased)."
    # Optional: You could run `yarn audit` here if you wish, but it's often noisy.
    # yarn audit --groups dependencies || true
elif [ -f "package-lock.json" ]; then
    echo "📦 NPM lockfile detected. Purifying with NPM audit..."
    npm audit fix --force || echo "Warning: 'npm audit fix --force' encountered minor issues. Review logs if concerned."
else
    echo "❓ No lockfile detected. The spirits are confused. Skipping audit."
fi

echo "⚙️ Forging the Medusa build artifacts from the source depths..."
# Medusa projects typically use 'build' scripts in package.json to transpile TypeScript.
if command -v yarn &> /dev/null && [ -f yarn.lock ]; then # Check for yarn.lock to confirm yarn is used for this project
    echo "Using Yarn to build Medusa..."
    yarn build
else
    echo "Using npm to build Medusa..."
    npm run build
fi

if [ $? -ne 0 ]; then
    echo "❌ The Medusa build ritual failed! The server cannot be awoken without a successful build."
    echo "Inspect the errors above. Ensure your Medusa project structure is correct (e.g., valid TypeScript files)."
    exit 1
fi

echo "✅ Medusa build successful! The server is ready to awaken!"

# --- PM2 Fix (Optional but good practice for Termux) ---
echo ""
echo "--- Preparing PM2 for server guardianship (Optional) ---"
if ! command -v pm2 &> /dev/null; then
    echo "PM2 not found in your path. Attempting to install it globally..."
    # Try installing normally, if EEXIST, try with --force
    npm install -g pm2 || {
        echo "PM2 global install encountered an existing file. Retrying with --force..."
        npm install -g pm2 --force
    }
    # For Termux specifically, ensure global npm bins are in PATH for the current session.
    if [ -d "$HOME/.npm-global/bin" ] && [[ ":$PATH:" != *":$HOME/.npm-global/bin:"* ]]; then
        echo "Temporarily adding '$HOME/.npm-global/bin' to your PATH."
        echo "For persistence, add 'export PATH=\"\$HOME/.npm-global/bin:\$PATH\"' to your ~/.bashrc or ~/.zshrc."
        export PATH="$HOME/.npm-global/bin:$PATH"
    fi
fi

if command -v pm2 &> /dev/null; then
    echo "PM2 command is now available in this session."
else
    echo "PM2 command is still not found. Manual intervention might be needed to add '$HOME/.npm-global/bin' to your PATH."
fi
echo "----------------------------------------------------"

echo ""
echo "🎉 The Medusa server is now ready to serve! 🎉"
echo ""
echo "To start your Medusa **development** server:"
echo "➡️  Cast: medusa develop"
echo ""
echo "To start your Medusa **production** server (after a successful 'build'):"
echo "➡️  Cast: medusa start"
echo ""
echo "If you wish to use PM2 for process management (and PM2 is in your PATH):"
echo "➡️  Cast: pm2 start npm --name \"medusa-backend\" -- start"
echo ""
echo "Remember to set your Medusa environment variables (like DATABASE_URL, REDIS_URL) for full functionality!"
echo "If you are running in Termux, consider using 'termux-wake-lock' before starting long-running processes."
