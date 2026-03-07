# MatsyaMitra - Supabase Quick Reference

## 🔗 Important Links

- **Dashboard:** https://supabase.com/dashboard/project/pdtmukcdndsbzxlwhxcy
- **Table Editor:** https://supabase.com/dashboard/project/pdtmukcdndsbzxlwhxcy/editor
- **SQL Editor:** https://supabase.com/dashboard/project/pdtmukcdndsbzxlwhxcy/sql/new
- **Storage:** https://supabase.com/dashboard/project/pdtmukcdndsbzxlwhxcy/storage/buckets
- **Auth Settings:** https://supabase.com/dashboard/project/pdtmukcdndsbzxlwhxcy/auth/users

## 🔑 Credentials

**Project URL:** `https://pdtmukcdndsbzxlwhxcy.supabase.co`  
**Project Ref:** `pdtmukcdndsbzxlwhxcy`

> ⚠️ **Security Note:** Never commit `.env` or `env.json` to Git!

## 📊 Database Tables

| Table | Purpose | RLS Enabled |
|-------|---------|-------------|
| `users` | User profiles | ✅ Yes |
| `zones` | Fishing zones | ✅ Yes |
| `predictions` | AI predictions | ✅ Yes |
| `catch_logs` | User catch data | ✅ Yes |
| `feedback` | User feedback | ✅ Yes |

## 🚀 Quick Commands

### Run Flutter App
```bash
flutter run
```

### Deploy Database Schema
```bash
python deploy_database.py
```

### View Storage Setup Instructions
```bash
python setup_storage.py
```

## ✅ Deployment Checklist

- [x] Database schema deployed
- [x] Environment variables configured
- [x] RLS policies enabled
- [ ] Storage bucket created (manual)
- [ ] Storage policies configured (manual)
- [ ] Authentication providers configured (optional)

## 📝 Next Steps

1. **Create Storage Bucket** - Run `python setup_storage.py` for instructions
2. **Test Authentication** - Sign up a test user in your Flutter app
3. **Add Sample Data** - Add zones and predictions for testing
4. **Configure Google OAuth** (optional) - If using Google Sign-In

## 🆘 Troubleshooting

**Can't connect to database?**
- Check credentials in `env.json`
- Verify IP not blocked in Supabase settings

**Photos not uploading?**
- Create `catch-photos` storage bucket
- Configure storage policies

**Authentication failing?**
- Check auth settings in Supabase dashboard
- Verify user trigger is working

---

For detailed information, see [DEPLOYMENT_GUIDE.md](file:///C:/Users/MYPC/.gemini/antigravity/brain/041aae78-7361-44a1-bd92-1d59e47f0af9/DEPLOYMENT_GUIDE.md)
