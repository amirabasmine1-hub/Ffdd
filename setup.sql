-- کل این فایل را در Supabase > SQL Editor بچسبانید و Run بزنید
-- توجه: جدول‌های قبلی (اگر ساخته بودید) پاک و از نو ساخته می‌شوند.

drop table if exists orders cascade;
drop table if exists products cascade;
drop table if exists shops cascade;
drop table if exists news cascade;

-- 1) اخبار (از پنل مدیریت اضافه می‌شود)
create table news (
  id bigint generated always as identity primary key,
  title text not null,
  body text,
  created_at timestamptz default now()
);

-- 2) فروشگاه‌ها (مدیر از پنل مدیریت می‌سازد)
create table shops (
  id bigint generated always as identity primary key,
  name text not null,
  manager_name text,
  description text,
  created_at timestamptz default now()
);

-- 3) محصولات (هر محصول مال یک فروشگاه است؛ با حذف فروشگاه، محصولاتش هم حذف می‌شوند)
create table products (
  id bigint generated always as identity primary key,
  shop_id bigint not null references shops(id) on delete cascade,
  name text not null,
  price numeric not null check (price >= 0),
  image_url text,
  description text,
  created_at timestamptz default now()
);

-- 4) سفارش‌ها
create table orders (
  id bigint generated always as identity primary key,
  customer_name text not null,
  phone text not null,
  items jsonb not null,
  total numeric not null,
  created_at timestamptz default now()
);

-- 5) فعال کردن RLS
alter table news enable row level security;
alter table shops enable row level security;
alter table products enable row level security;
alter table orders enable row level security;

-- 6) دسترسی‌ها
-- چون رمز مدیریت فقط داخل index.html چک می‌شود، سایت با کلید anon کار می‌کند
-- و افزودن/حذف برای anon باز است (امنیت پایین، طبق خواسته).
create policy "news_read"   on news for select using (true);
create policy "news_insert" on news for insert with check (true);
create policy "news_delete" on news for delete using (true);

create policy "shops_read"   on shops for select using (true);
create policy "shops_insert" on shops for insert with check (true);
create policy "shops_delete" on shops for delete using (true);

create policy "products_read"   on products for select using (true);
create policy "products_insert" on products for insert with check (true);
create policy "products_delete" on products for delete using (true);

create policy "orders_read"   on orders for select using (true);
create policy "orders_insert" on orders for insert with check (true);
create policy "orders_delete" on orders for delete using (true);

-- هیچ داده‌ی نمونه‌ای اضافه نشده؛ همه‌چیز از پنل مدیریت ساخته می‌شود.
