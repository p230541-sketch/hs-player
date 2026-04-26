# Deploy VibeStream to Netlify

## 🌐 Live Web App Deployment

Deploy your Flutter app as a web application accessible from any browser!

---

## 🚀 Quick Deployment (5 Minutes)

### Method 1: Deploy via Netlify Dashboard (Easiest)

#### Step 1: Sign Up for Netlify
1. Go to: **https://app.netlify.com/signup**
2. Click **"Sign up with GitHub"**
3. Authorize Netlify

#### Step 2: Create New Site
1. Click **"Add new site"** → **"Import an existing project"**
2. Click **"Deploy with GitHub"**
3. Select your repository: **p230541-sketch/vibestream**
4. Authorize Netlify to access the repository

#### Step 3: Configure Build Settings
**Build command:**
```bash
flutter build web --release
```

**Publish directory:**
```
build/web
```

**Build environment variables:**
- `FLUTTER_VERSION` = `stable` (or specific version like `3.24.0`)

**Important:** Make sure to enable the **netlify-plugin-flutter** plugin (it will be auto-detected from `netlify.toml`)

#### Step 4: Deploy
1. Click **"Deploy site"**
2. Wait 5-10 minutes for build
3. Your site will be live! 🎉

#### Step 5: Get Your URL
- Netlify will give you a URL like: `https://random-name-123456.netlify.app`
- You can customize it in **Site settings** → **Change site name**
- Example: `https://vibestream.netlify.app`

---

## 📋 Alternative: Deploy via Netlify CLI

### Step 1: Install Netlify CLI
```bash
npm install -g netlify-cli
```

### Step 2: Build Flutter Web
```bash
cd haseeb
flutter build web --release
```

### Step 3: Deploy
```bash
netlify deploy --prod --dir=build/web
```

Follow the prompts:
- Authorize with GitHub
- Create new site or link existing
- Confirm deployment

---

## 🔧 Configuration Files

### `netlify.toml` (Main Configuration)
This file tells Netlify how to build your app:
- **Build command**: `flutter build web --release`
- **Publish directory**: `build/web`
- **Flutter version**: `stable` (latest stable version)
- **Plugin**: `netlify-plugin-flutter` (automatically installs Flutter SDK)
- **Redirects**: All routes redirect to `index.html` for client-side routing

The plugin handles:
- ✅ Installing Flutter SDK
- ✅ Setting up PATH
- ✅ Caching Flutter dependencies
- ✅ Optimizing build time

### `build.sh` (Legacy - Not Used)
This file is kept for reference but not used with the plugin approach.

---

## ⚙️ Build Settings Explained

### Build Command
```bash
flutter build web --release
```
This command:
1. Uses Flutter SDK installed by the plugin
2. Builds optimized production web app
3. Outputs to `build/web` directory

### Publish Directory
```
build/web
```
This is where Flutter outputs the web build.

### Flutter Plugin
The `netlify-plugin-flutter` automatically:
- Downloads and installs Flutter SDK
- Configures environment
- Caches dependencies for faster builds
- Handles all Flutter setup

### Environment Variables
Set in Netlify dashboard:
- `FLUTTER_VERSION=stable` (or `3.24.0` for specific version)
- Optional: `SUPABASE_URL`, `SUPABASE_ANON_KEY`

---

## 🌐 What Gets Deployed

Your web app will include:
- ✅ Full Flutter web application
- ✅ All features (that work on web)
- ✅ Responsive design
- ✅ PWA capabilities
- ✅ Fast loading with CDN

### Features That Work on Web:
- ✅ Authentication (email, Google OAuth)
- ✅ Music search
- ✅ Music playback (with limitations)
- ✅ Library management
- ✅ Cloud sync
- ✅ Beautiful UI

### Limitations on Web:
- ⚠️ Audio playback may have browser restrictions
- ⚠️ No background playback
- ⚠️ No lock screen controls
- ⚠️ Some mobile-specific features

---

## 🎨 Custom Domain (Optional)

### Add Your Own Domain:
1. Go to **Site settings** → **Domain management**
2. Click **"Add custom domain"**
3. Enter your domain (e.g., `vibestream.com`)
4. Follow DNS configuration instructions
5. Wait for DNS propagation (up to 24 hours)
6. Netlify provides free HTTPS!

---

## 🔄 Continuous Deployment

Once set up, Netlify will automatically:
- ✅ Build on every push to main branch
- ✅ Deploy automatically
- ✅ Show build status
- ✅ Provide preview URLs for PRs

### Trigger Manual Deploy:
1. Go to **Deploys** tab
2. Click **"Trigger deploy"**
3. Select **"Deploy site"**

---

## 📊 Netlify Features You Get

### Free Tier Includes:
- ✅ 100 GB bandwidth/month
- ✅ 300 build minutes/month
- ✅ Automatic HTTPS
- ✅ CDN distribution
- ✅ Continuous deployment
- ✅ Deploy previews
- ✅ Form handling
- ✅ Serverless functions

---

## 🐛 Troubleshooting

### Build Fails with "flutter: command not found"
**Solution:** The plugin should auto-install Flutter. If it fails:
1. Check that `netlify.toml` includes the plugin section
2. Verify `FLUTTER_VERSION` environment variable is set
3. Try setting `FLUTTER_VERSION=stable` in Netlify dashboard

### Build Fails with "exit code 127"
**Solution:** This means Flutter binary not found. Fixed by using the plugin!
- Make sure `netlify.toml` has `[[plugins]]` section
- Plugin will be auto-detected and installed

**Error:** "Build timeout"
**Solution:** Increase build timeout in Netlify settings (up to 15 minutes on free tier)

### Site Loads But Blank
**Error:** White screen
**Solution:** Check browser console for errors. May need to adjust web renderer:
```bash
flutter build web --release --web-renderer html
```

### Audio Not Playing
**Error:** Audio doesn't work
**Solution:** Browser restrictions. Users need to interact with page first (click play button).

---

## 🔐 Environment Variables

If you want to hide your Supabase keys:

### Step 1: Add to Netlify
1. Go to **Site settings** → **Environment variables**
2. Add:
   - `SUPABASE_URL` = your Supabase URL
   - `SUPABASE_ANON_KEY` = your anon key

### Step 2: Update Code
Modify `lib/config/supabase_config.dart` to read from environment:
```dart
static const String supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://ansbcalsmlbfaxmucvqc.supabase.co',
);
```

---

## 📱 Progressive Web App (PWA)

Your Flutter web app is automatically a PWA!

### Features:
- ✅ Install to home screen
- ✅ Offline support (with service worker)
- ✅ App-like experience
- ✅ Push notifications (if configured)

### To Install:
1. Visit your Netlify URL
2. Browser will show "Install app" prompt
3. Click install
4. App appears on home screen!

---

## 🎯 Post-Deployment Checklist

After deployment:
- [ ] Visit your Netlify URL
- [ ] Test authentication
- [ ] Test music search
- [ ] Test music playback
- [ ] Test on mobile browser
- [ ] Test on desktop browser
- [ ] Check responsive design
- [ ] Test PWA installation
- [ ] Share with friends!

---

## 📈 Analytics (Optional)

### Add Google Analytics:
1. Get GA tracking ID
2. Add to `web/index.html`:
```html
<script async src="https://www.googletagmanager.com/gtag/js?id=GA_TRACKING_ID"></script>
```

### Netlify Analytics:
1. Go to **Analytics** tab
2. Enable Netlify Analytics ($9/month)
3. Get detailed visitor stats

---

## 🚀 Deployment Workflow

```
1. Push code to GitHub
   ↓
2. Netlify detects push
   ↓
3. Runs build.sh
   ↓
4. Builds Flutter web
   ↓
5. Deploys to CDN
   ↓
6. Site is live! 🎉
```

---

## 🎉 Success!

Once deployed, you'll have:
- ✅ Live web app accessible worldwide
- ✅ Automatic HTTPS
- ✅ Fast CDN delivery
- ✅ Continuous deployment
- ✅ Free hosting!

**Your app will be at:**
`https://your-site-name.netlify.app`

---

## 📞 Need Help?

### Netlify Resources:
- **Docs:** https://docs.netlify.com
- **Community:** https://answers.netlify.com
- **Status:** https://www.netlifystatus.com

### Common Issues:
- Build fails → Check build logs
- Site blank → Check browser console
- Audio issues → Browser restrictions
- Slow loading → Enable caching

---

## 🎯 Next Steps

After deployment:
1. ✅ Test all features
2. ✅ Share with friends
3. ✅ Get feedback
4. ✅ Add custom domain
5. ✅ Enable analytics
6. ✅ Promote your app!

---

## 💡 Pro Tips

### Optimize Performance:
- Enable Netlify's asset optimization
- Use `--web-renderer canvaskit` for better graphics
- Enable caching headers
- Compress images

### SEO:
- Add meta tags in `web/index.html`
- Create `sitemap.xml`
- Add `robots.txt`
- Submit to Google Search Console

### Security:
- Enable Netlify's security headers
- Use environment variables for secrets
- Enable CORS if needed
- Add Content Security Policy

---

## 📊 Comparison: Netlify vs Others

| Feature | Netlify | Vercel | Firebase |
|---------|---------|--------|----------|
| Free tier | ✅ 100GB | ✅ 100GB | ✅ 10GB |
| Build time | ✅ 15min | ✅ 45min | ❌ Manual |
| Custom domain | ✅ Free | ✅ Free | ✅ Free |
| HTTPS | ✅ Auto | ✅ Auto | ✅ Auto |
| CDN | ✅ Yes | ✅ Yes | ✅ Yes |
| Flutter support | ✅ Great | ✅ Great | ⚠️ Manual |

**Verdict:** Netlify is perfect for Flutter web apps!

---

## ✅ Summary

**To deploy to Netlify:**

1. Go to: https://app.netlify.com/signup
2. Sign in with GitHub
3. Import your repository: **p230541-sketch/vibestream**
4. Netlify will auto-detect settings from `netlify.toml`
5. Set environment variable: `FLUTTER_VERSION=stable`
6. Deploy!
7. Your app is live! 🎉

**The plugin handles everything:**
- ✅ Installs Flutter SDK automatically
- ✅ Configures build environment
- ✅ Caches dependencies
- ✅ Optimizes build time

**Deployment time:** 5-10 minutes  
**Cost:** FREE  
**Result:** Live web app accessible worldwide!

---

*Ready to deploy? Let's go! 🚀*
