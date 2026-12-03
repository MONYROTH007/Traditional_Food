-- Archive dump made 2026-12-03 03:05 UTC
-- Your schemas, tables, functions, policies, triggers, grants and rows, plus storage bucket settings and policies.
-- No user accounts, no keys, no photo files. Email columns are replaced with placeholders.
begin;
set local check_function_bodies = off;
set local search_path = public, extensions;

create extension if not exists pgcrypto with schema extensions;
create extension if not exists "uuid-ossp" with schema extensions;

CREATE OR REPLACE FUNCTION public.is_reviewer()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (
    select 1
    from public.reviewers
    where user_id = (select auth.uid())
  );
$function$
;

CREATE OR REPLACE FUNCTION public.review_entry(entry_id uuid, decision text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.is_reviewer() then
    return false;
  end if;

  if decision not in ('published', 'returned') then
    return false;
  end if;

  update public.entries
  set status = decision
  where id = entry_id
    and status = 'pending';

  return found;
end;
$function$
;

create table public.entries (
  id uuid default gen_random_uuid() not null,
  title text not null,
  title_en text,
  ingredients text not null,
  steps text not null,
  source text,
  photo_url text,
  created_at timestamp with time zone default now() not null,
  owner uuid,
  status text default 'pending'::text not null,
  ingredients_en text,
  steps_en text,
  source_en text,
  constraint entries_pkey PRIMARY KEY (id)
);

create table public.notes (
  id uuid default gen_random_uuid() not null,
  name text not null,
  email text,
  message text not null,
  owner uuid,
  created_at timestamp with time zone default now() not null,
  constraint notes_pkey PRIMARY KEY (id)
);

create table public.reviewers (
  user_id uuid not null,
  constraint reviewers_pkey PRIMARY KEY (user_id)
);

insert into public.entries (id, title, title_en, ingredients, steps, source, photo_url, created_at, owner, status, ingredients_en, steps_en, source_en) overriding system value select id, title, title_en, ingredients, steps, source, photo_url, created_at, owner, status, ingredients_en, steps_en, source_en from json_populate_recordset(null::public.entries, E'[{"id":"54fa216b-af25-4794-88a4-8a0d6ca2f241","title":"សម្ល​សាកល្បង QA","title_en":null,"ingredients":"សាច់គោ ៣០០ ក្រាម\\nទឹកត្រី ១ ស្លាបព្រា\\nខ្ទឹមស ២ ផ្លែ","steps":"ដាំខ្ទះឱ្យក្តៅ រួចឆាសាច់រហូតឈ្អិន។\\nដាក់ទឹកត្រី រួចលើកចុះ។","source":"QA Delete Me","photo_url":"https://hyoltbbuzpmwlvdxjpuj.supabase.co/storage/v1/object/public/photos/f3598617-2649-4ea4-b300-fcdf96b10573/0dc9632d-5562-4fdb-8bd5-be025d9d400d.jpg","created_at":"2026-11-22T14:49:54.67687+00:00","owner":"f3598617-2649-4ea4-b300-fcdf96b10573","status":"pending","ingredients_en":null,"steps_en":null,"source_en":null}, 
 {"id":"cd70ae11-80fc-4a9d-8e78-50ac5ed1dbae","title":"សម្ល​សាកល្បង QA","title_en":null,"ingredients":"សាច់គោ ៣០០ ក្រាម\\nទឹកត្រី ១ ស្លាបព្រា\\nខ្ទឹមស ២ ផ្លែ","steps":"ដាំខ្ទះឱ្យក្តៅ រួចឆាសាច់រហូតឈ្អិន។\\nដាក់ទឹកត្រី រួចលើកចុះ។","source":"QA Delete Me","photo_url":"https://hyoltbbuzpmwlvdxjpuj.supabase.co/storage/v1/object/public/photos/a6697f73-6dd3-444b-a95c-09ad9b21b6fb/4e8bd948-ab43-43bd-a659-4703caa849df.jpg","created_at":"2026-11-22T14:52:26.747033+00:00","owner":"a6697f73-6dd3-444b-a95c-09ad9b21b6fb","status":"pending","ingredients_en":null,"steps_en":null,"source_en":null}, 
 {"id":"a959f788-07ca-4a52-9ca3-90b460e88880","title":"ថសាថ","title_en":"fea","ingredients":"ថសាថថឹសថដឹថឹថ","steps":"ថឹាសសថដឹថថឹសឹថថេងេថដាដថេាថ","source":"ថសថាសថ","photo_url":"https://hyoltbbuzpmwlvdxjpuj.supabase.co/storage/v1/object/public/photos/be11ed67-87fc-4bb6-9f11-8511b161fc3c/a2b5d848-4eae-4a05-9999-c2abdbc990f3.jpg","created_at":"2026-11-22T14:55:54.342968+00:00","owner":"be11ed67-87fc-4bb6-9f11-8511b161fc3c","status":"returned","ingredients_en":"fade","steps_en":"fead","source_en":"feast"}, 
 {"id":"a6e9d991-13d7-4f0b-a5ab-57425752b661","title":"ខមាំ","title_en":"khor mam","ingredients":"សាច់ជ្រូក\\nការ៉ុត\\nស្ពៃ\\nបន្លែ\\nមាំ\\nស្ករ\\nអំបិល\\nទឹកត្រី","steps":"១ ដាំទឹក\\n២ ដាក់មាំចូល\\n៣ ហាន់សាច់\\n៤​លាងបន្លែ\\n៥ ស្ងោរសាច់","source":"បាត់ដំបង","photo_url":"https://hyoltbbuzpmwlvdxjpuj.supabase.co/storage/v1/object/public/photos/be11ed67-87fc-4bb6-9f11-8511b161fc3c/b90607dd-d392-47f3-acae-190845dfe590.jpg","created_at":"2026-11-22T15:01:32.424987+00:00","owner":"be11ed67-87fc-4bb6-9f11-8511b161fc3c","status":"published","ingredients_en":"vegetable\\npork\\nsugar\\nfish sauce","steps_en":"1. boil water\\n2. cut the meat...","source_en":"Battambang"}, 
 {"id":"567945a4-ca3f-4b5b-ab12-8315b321e306","title":"ក្រឡាន","title_en":"Kralan","ingredients":"អង្ករដំណើប ៥០០ ក្រាម ត្រាំមួយយប់\\nសណ្ដែកខ្មៅ ១៥០ ក្រាម ស្ងោរឱ្យទន់\\nទឹកដូងខាប់ស្រស់ ១ ពែង\\nស្ករត្នោត ២ ស្លាបព្រា និងអំបិល ១ ស្លាបព្រាកាហ្វេ\\nបំពង់ឫស្សីស្រស់ កាត់ជាកំណាត់ ៣០ សង់ទីម៉ែត្រ\\nស្លឹកចេក ឬសំបកដូង សម្រាប់ស្ទះមាត់បំពង់","steps":"1. លាយអង្ករដំណើបដែលត្រាំរួច ជាមួយសណ្ដែកខ្មៅស្ងោរ ទឹកដូងខាប់ ស្ករត្នោត និងអំបិល។\\n2. ច្រកល្បាយបាយដំណើបចូលបំពង់ឫស្សីស្អាតឱ្យណែន ទុកចន្លោះខាងលើ ៥ សង់ទីម៉ែត្រ។\\n3. ស្ទះមាត់បំពង់ឱ្យជិតដោយស្លឹកចេកបត់ និងសំបកដូង។\\n4. អាំងបំពង់ឫស្សីលើធ្យូងយឺតៗ បង្វិលជាប្រចាំ រយៈពេល ១ ទៅ ១ ម៉ោងកន្លះ រហូតសំបកខាងក្រៅឆេះខ្មៅ។\\n5. បកសំបកឫស្សីដែលឆេះចេញ នឹងឃើញបាយដំណើបអាំងផ្អែម ក្រអូបក្លិនដូង។","source":"តូបលក់តាមដងផ្លូវជាតិលេខ ៥","photo_url":"/src/assets/kralan.jpg","created_at":"2026-09-25T07:24:58.377035+00:00","owner":"c6246f4b-8e45-4914-bca8-7ac865d4330f","status":"published","ingredients_en":"500g glutinous sticky rice, soaked overnight\\n150g black beans, pre-cooked until tender\\n1 cup fresh thick coconut milk\\n2 tbsp palm sugar & 1 tsp salt\\nFresh hollow bamboo stalks, cut into 30cm sections\\nBanana leaf or coconut husk plugs","steps_en":"1. Mix soaked glutinous rice with cooked black beans, thick coconut milk, palm sugar, and salt.\\n2. Pack the sticky rice mixture tightly into clean bamboo tubes, leaving 5cm space at the top.\\n3. Seal open ends securely with folded banana leaf and coconut husk.\\n4. Roast bamboo stalks slowly over charcoal embers, rotating regularly for 1 to 1.5 hours until outer bamboo charrs.\\n5. Peel back outer charred bamboo skin to reveal sweet, coconut-scented roast sticky rice.","source_en":"Roadside stalls on National Road 5"}, 
 {"id":"222de980-0f43-472a-adbf-b96bcfdf7fe5","title":"សង្វាក់","title_en":"Song Vak","ingredients":"ត្រីទឹកសាបតូចៗ សម្អាតស្អាត ៤០០ ក្រាម\\nគ្រឿងលឿង ២ ស្លាបព្រា បន្ថែមខ្សាយ\\nល្ហុងខ្ចីចិតជាសរសៃ ១ ពែង\\nទឹកស្ងោរត្រីថ្លា ៤ ពែង\\nទឹកត្រី ១ ស្លាបព្រា និងទឹកក្រូចឆ្មា ១ ស្លាបព្រា\\nស្លឹកជីរនាងវងស្រស់ និងម្ទេសព្រិច","steps":"1. ដាំទឹកស្ងោរត្រីថ្លាឱ្យពុះតិចៗ ជាមួយគ្រឿង និងខ្សាយចិតជាចំណិត។\\n2. ដាក់ត្រីចូលថ្នមៗ រួចស្ងោរលើភ្លើងមធ្យមរយៈពេល ៨ នាទី ដោយមិនកូរ។\\n3. បន្ថែមល្ហុងខ្ចីចិតជាសរសៃ ស្ងោររហូតទន់ល្មម តែនៅគ្រឿប។\\n4. ប្រុងរសជាតិដោយទឹកត្រី និងទឹកក្រូចឆ្មា រួចលើកចុះពីភ្លើង។\\n5. ដាក់ស្លឹកជីរនាងវង និងម្ទេសស្រស់ពីលើ មុនពេលបរិភោគ។","source":"ផ្ទះបាយតាមមាត់ទន្លេសង្កែ","photo_url":"/src/assets/song-vak.jpg","created_at":"2026-09-25T07:24:58.377035+00:00","owner":"c6246f4b-8e45-4914-bca8-7ac865d4330f","status":"published","ingredients_en":"400g small freshwater fish, cleaned\\n2 tbsp yellow kroeung paste with extra fingerroot (ksay)\\n1 cup young green papaya, julienned\\n4 cups clear fish stock\\n1 tbsp fish sauce & 1 tbsp lime juice\\nFresh holy basil leaves & bird''s eye chilies","steps_en":"1. Bring clear fish stock to a simmer with kroeung and sliced fingerroot.\\n2. Slide in freshwater fish and simmer on medium heat for 8 minutes without stirring.\\n3. Add julienned young papaya and cook until tender-crisp.\\n4. Season with fish sauce and lime juice; remove from heat.\\n5. Garnish with holy basil and fresh chilies before serving.","source_en":"Sangkae riverside kitchens"}, 
 {"id":"5d19e2cf-5a29-43bb-a0a4-21be769c26a4","title":"ឡតជ្រក់ល្ហុង","title_en":"Lort Jrouk","ingredients":"នំឡតស្រស់ ៣០០ ក្រាម\\nសាច់ជ្រូក ឬសាច់គោ ចិតស្ដើង ១៥០ ក្រាម\\nពងមាន់ ២ គ្រាប់ វាយឱ្យរលាយ\\nសណ្ដែកបណ្ដុះ និងគូឆាយស្រស់ ១ ពែង\\nល្ហុងជ្រក់ កន្លះពែង\\nទឹកស៊ីអ៊ីវ ២ ស្លាបព្រា ទឹកត្រី ១ ស្លាបព្រា ស្ករត្នោត ១ ស្លាបព្រាកាហ្វេ\\nខ្ទឹមស ២ ផ្លែ ចិញ្ច្រាំម៉ត់","steps":"1. ឆាខ្ទឹមសចិញ្ច្រាំ និងសាច់ជ្រូកចិតស្ដើងក្នុងខ្ទះក្តៅ រហូតឈ្អិនស្រឡះ។\\n2. រុញសាច់ទៅម្ខាង ចាក់ពងមាន់ចូល រួចឆាឱ្យរាយថ្នមៗ។\\n3. ដាក់នំឡត ទឹកស៊ីអ៊ីវ ទឹកត្រី និងស្ករត្នោត រួចឆាលឿនៗលើភ្លើងខ្លាំង។\\n4. បន្ថែមសណ្ដែកបណ្ដុះ គូឆាយ និងល្ហុងជ្រក់ រួចស្លាបចេញបរិភោគក្តៅៗ។","source":"តូបលក់មីនៅផ្សារបឹងឈូក","photo_url":"/src/assets/lort-jrouk.jpg","created_at":"2026-09-25T07:24:58.377035+00:00","owner":"c6246f4b-8e45-4914-bca8-7ac865d4330f","status":"published","ingredients_en":"300g fresh Lort pin noodles\\n150g pork or beef, thinly sliced\\n2 eggs, beaten\\n1 cup fresh bean sprouts & garlic chives\\n1/2 cup pickled green papaya (Jrouk Lhong)\\n2 tbsp soy sauce, 1 tbsp fish sauce, 1 tsp palm sugar\\n2 cloves garlic, minced","steps_en":"1. Sauté minced garlic and sliced pork in a hot wok until cooked through.\\n2. Push meat aside, pour in beaten eggs, and scramble lightly.\\n3. Add pin noodles, soy sauce, fish sauce, and palm sugar; stir-fry rapidly over high heat.\\n4. Toss in fresh bean sprouts, chives, and pickled papaya before serving hot.","source_en":"Psar Boeung Chhouk noodle stalls"}, 
 {"id":"e1041cbc-1464-4bbe-a805-cdcb2034a553","title":"ឡាបខ្មែរ","title_en":"Larb Khmer","ingredients":"សាច់គោ ឬសាច់ជ្រូកសុទ្ធ ចិញ្ច្រាំម៉ត់ ៤០០ ក្រាម\\nម្សៅអង្ករលីង ២ ស្លាបព្រា\\nប្រហុកចិញ្ច្រាំម៉ត់ ១ ស្លាបព្រា រំលាយក្នុងទឹកក្តៅ ២ ស្លាបព្រា\\nទឹកក្រូចឆ្មាស្រស់ ៣ ស្លាបព្រា\\nទឹកត្រី ២ ស្លាបព្រា\\nម្ទេសព្រិចស្រស់ ៣ គ្រាប់ ចិតស្ដើង\\nខ្ទឹមក្រហម ៤ ផ្លែ ចិតស្ដើង\\nស្លឹកជីរស្រស់ ១ ពែង (ជីអង្កាម ស្លឹកម្អម ស្លឹកជីរនាងវង)\\nស្លឹកស្ពៃក្តោបស្រស់ និងសណ្ដែកកួរ សម្រាប់ខ្ចប់បរិភោគ","steps":"1. ដាំខ្ទះលើភ្លើងមធ្យម រួចឆាសាច់ចិញ្ច្រាំជាមួយប្រហុករំលាយ រហូតឈ្អិនស្រឡះ។\\n2. ដួសសាច់ដាក់ចានលាយ ទុកឱ្យត្រជាក់បន្តិចប្រហែល ២ នាទី។\\n3. ដាក់ទឹកក្រូចឆ្មា ទឹកត្រី ម្ទេសព្រិច និងខ្ទឹមក្រហមចិត រួចលាយឱ្យសព្វ ដើម្បីជ្រាបរសជាតិ។\\n4. លាយម្សៅអង្ករលីង និងស្លឹកជីរស្រស់ហែក មុនពេលបរិភោគមួយភ្លែត។\\n5. បរិភោគភ្លាមៗ ជាមួយស្លឹកស្ពៃក្តោបស្រស់ និងសណ្ដែកកួរសម្រាប់ខ្ចប់។","source":"តុបាយគ្រួសារក្នុងក្រុងបាត់ដំបង","photo_url":"/src/assets/larb-khmer.jpg","created_at":"2026-09-25T07:24:58.377035+00:00","owner":"c6246f4b-8e45-4914-bca8-7ac865d4330f","status":"published","ingredients_en":"400g lean beef or pork, finely minced\\n2 tbsp toasted rice powder (phlea/larb rice)\\n1 tbsp prahok, finely chopped & dissolved in 2 tbsp warm water\\n3 tbsp fresh lime juice\\n2 tbsp fish sauce\\n3 fresh bird''s eye chilies, thinly sliced\\n4 shallots, thinly sliced\\n1 cup fresh herbs (sawtooth coriander, mint, Thai basil)\\nCrisp raw cabbage leaves & green long beans for serving","steps_en":"1. Heat a skillet over medium heat and stir-fry the minced meat with dissolved prahok until fully cooked through.\\n2. Transfer cooked meat to a mixing bowl and allow to cool slightly for 2 minutes.\\n3. Add lime juice, fish sauce, bird''s eye chilies, and sliced shallots; mix thoroughly to infuse flavor.\\n4. Fold in toasted rice powder and torn fresh herbs right before serving.\\n5. Serve immediately alongside crisp cabbage leaves and green long beans for wrapping.","source_en":"Family tables across Battambang town"}, 
 {"id":"e034e98b-e7dd-4f4d-ac1c-01a0cfce67e5","title":"មីកូឡា/មីកាឡា","title_en":"Mee Kola","ingredients":"មីពងមាន់ស្រស់ ៣០០ ក្រាម ស្ងោររួចលាយប្រេងល្ងបន្តិច\\nសាច់ជ្រូកស្មា ចិញ្ច្រាំម៉ត់ ២០០ ក្រាម\\nសណ្ដែកដីលីង ២ ស្លាបព្រា បុឱ្យខ្ទេចគ្រើម\\nពងមាន់ស្ងោរ ២ គ្រាប់ ពុះជាពាក់កណ្ដាល\\nសណ្ដែកបណ្ដុះស្រស់ និងត្រសក់ចិតជាសរសៃ ១ ពែង\\nទឹកអំពិលផ្អែម ២ ស្លាបព្រា\\nទឹកស៊ីអ៊ីវ ១ ស្លាបព្រា និងស្ករត្នោត ១ ស្លាបព្រាកាហ្វេ\\nជីវ៉ាន់ស៊ុយស្រស់ និងក្រូចឆ្មាចិតជាចំណិត សម្រាប់បរិភោគ","steps":"1. ក្នុងខ្ទះតូច ដាំសាច់ជ្រូកចិញ្ច្រាំជាមួយទឹកស៊ីអ៊ីវ ស្ករត្នោត និងអំពិល រហូតខាប់រលោង មានរសជាតិផ្អែមប្រៃ។\\n2. ចែកមីដែលស្ងោររួច ដាក់ក្នុងចានក្តៅៗ។\\n3. ដួសទឹកសាច់ជ្រូកអំពិលក្តៅៗ ចាក់ពីលើមីឱ្យបានច្រើន។\\n4. ដាក់សណ្ដែកដីលីងបុ ពងមាន់ស្ងោរពុះ សណ្ដែកបណ្ដុះស្រស់ និងត្រសក់ចិតសរសៃពីលើ។\\n5. ដាក់ជីវ៉ាន់ស៊ុយ រួចបរិភោគក្តៅៗ ជាមួយក្រូចឆ្មាចំហៀង។","source":"តូបលក់មីនៅផ្សារបឹងឈូក","photo_url":"/src/assets/mee-kola.jpg","created_at":"2026-09-25T07:24:58.377035+00:00","owner":"c6246f4b-8e45-4914-bca8-7ac865d4330f","status":"published","ingredients_en":"300g fresh egg noodles, boiled & tossed in a drop of sesame oil\\n200g pork shoulder, finely minced\\n2 tbsp roasted peanuts, coarsely crushed\\n2 hard-boiled eggs, halved\\n1 cup fresh bean sprouts and julienned cucumber\\n2 tbsp sweet tamarind sauce\\n1 tbsp soy sauce & 1 tsp palm sugar\\nFresh coriander & lime wedges for serving","steps_en":"1. In a small wok, simmer minced pork with soy sauce, palm sugar, and tamarind until glossy and savory-sweet.\\n2. Divide cooked egg noodles evenly into warm serving bowls.\\n3. Spoon the hot pork tamarind sauce generously over the noodles.\\n4. Top with crushed roasted peanuts, hard-boiled egg halves, fresh bean sprouts, and cucumber julienne.\\n5. Garnish with coriander and serve hot with fresh lime wedges on the side.","source_en":"Psar Boeung Chhouk noodle stalls"}, 
 {"id":"0a329ecd-679c-4686-bebc-6b99976dcf3a","title":"ទឹកគ្រឿង","title_en":"Teuk Kreung","ingredients":"សាច់ត្រីឆ្ដោរ ឬត្រីរ៉ស់ ៣០០ ក្រាម\\nគ្រឿងលឿង ៣ ស្លាបព្រា (ស្លឹកគ្រៃ រមៀត រំដេង ខ្ទឹមស ស្លឹកក្រូចសើច)\\nប្រហុកចំហុយ និងកិនម៉ត់ ១ ស្លាបព្រា\\nសណ្ដែកដីលីង ២ ស្លាបព្រា បុឱ្យខ្ទេច\\nសាច់អំពិល ១ ស្លាបព្រា រំលាយក្នុងទឹក\\nទឹកស្ងោរត្រី ឬទឹកស្អាត ៣ ពែង\\nទឹកត្រី ១ ស្លាបព្រា និងស្ករត្នោត ១ ស្លាបព្រាកាហ្វេ\\nចានបន្លែស្រស់ និងបន្លែលុញតាមរដូវ (ត្រប់ សណ្ដែកប្រពាយ សណ្ដែកកួរ)","steps":"1. ស្ងោរសាច់ត្រីក្នុងទឹករហូតទន់ រួចហែកសាច់ត្រី និងបុថ្នមៗជាមួយគ្រឿង និងប្រហុកក្នុងត្បាល់។\\n2. ក្នុងឆ្នាំងស៊ុប ដាំទឹកស្ងោរត្រី ល្បាយត្រីគ្រឿងបុ និងទឹកអំពិល លើភ្លើងមធ្យមរយៈពេល ១៥ នាទី។\\n3. លាយសណ្ដែកដីលីងបុ ទឹកត្រី និងស្ករត្នោត រួចប្រុងរសជាតិឱ្យមានជាតិជូរ ប្រៃ និងក្លិនប្រហុកស្មើគ្នា។\\n4. ដួសស៊ុបដាក់ចាន រួចបរិភោគជាមួយចានបន្លែស្រស់ និងបន្លែចំហុយឱ្យបានច្រើន។","source":"ផ្ទះអ្នកភូមិឯកភ្នំ","photo_url":"/src/assets/teuk-kreung.jpg","created_at":"2026-09-25T07:24:58.377035+00:00","owner":"c6246f4b-8e45-4914-bca8-7ac865d4330f","status":"published","ingredients_en":"300g freshwater catfish or snakehead fish fillets\\n3 tbsp yellow kroeung (lemongrass, turmeric, galangal, garlic, kaffir lime leaf)\\n1 tbsp prahok, steamed and mashed\\n2 tbsp roasted peanuts, pounded\\n1 tbsp tamarind paste dissolved in water\\n3 cups fish broth or filtered water\\n1 tbsp fish sauce & 1 tsp palm sugar\\nFresh platter of raw & blanched seasonal vegetables (eggplant, winged beans, long beans)","steps_en":"1. Poach fish fillets in water until tender; flake fish meat and gently pound with kroeung and prahok in a mortar.\\n2. In a soup pot, simmer fish broth, the pounded fish-kroeung mixture, and tamarind juice over medium heat for 15 minutes.\\n3. Stir in crushed roasted peanuts, fish sauce, and palm sugar; adjust seasoning to balance sour, savory, and prahok richness.\\n4. Ladle soup into bowls and serve alongside an abundant platter of fresh raw and steamed vegetables.","source_en":"Ek Phnom village homes"}, 
 {"id":"0007751f-10b3-4606-86e6-e34d24794a0f","title":"នំបញ្ចុក","title_en":"Num Banh Chok","ingredients":"នំបញ្ចុកស្រស់ ៥០០ ក្រាម\\nសាច់ត្រីឆ្លាំង ឬត្រីទីឡាពៀ ៤០០ ក្រាម\\nគ្រឿងលឿង ៤ ស្លាបព្រា\\nប្រហុកច្រោះជាមួយទឹកក្តៅ ២ ស្លាបព្រា\\nទឹកដូងខាប់ ៤ ពែង និងទឹកដូងស្ដើង ២ ពែង\\nទឹកត្រី ២ ស្លាបព្រា និងស្ករត្នោត ១ ស្លាបព្រា\\nគ្រឿងផ្សំបន្ថែម៖ ត្រយូងចេកចិតសរសៃ ត្រសក់ ស្លឹកម្អម ដើមត្រកួន","steps":"1. ស្ងោរសាច់ត្រីជាមួយអំបិល ដកឆ្អឹងចេញ រួចបុសាច់ត្រីជាមួយគ្រឿងក្នុងត្បាល់ឈើរហូតម៉ត់។\\n2. ក្នុងឆ្នាំងដី ដាំទឹកដូងស្ដើងជាមួយប្រហុកច្រោះ និងល្បាយត្រីគ្រឿងបុ រយៈពេល ២០ នាទី។\\n3. បន្ថែមទឹកដូងខាប់ ទឹកត្រី និងស្ករត្នោត។ ដាំលើភ្លើងតិចៗ កុំឱ្យពុះហូរចេញ។\\n4. ដាក់នំបញ្ចុកស្រស់ក្នុងចានជ្រៅ រួចចាក់ទឹកសម្លត្រីក្តៅៗពីលើ។\\n5. បរិភោគជាមួយត្រយូងចេកចិតសរសៃ ត្រសក់ចិតសរសៃ និងស្លឹកម្អមស្រស់។","source":"ផ្សារណាត់ពេលព្រឹក","photo_url":"/src/assets/num-banh-chok.jpg","created_at":"2026-09-25T07:24:58.377035+00:00","owner":"c6246f4b-8e45-4914-bca8-7ac865d4330f","status":"published","ingredients_en":"500g fresh fermented rice noodles (Num Banh Chok)\\n400g mudfish or tilapia fillets\\n4 tbsp yellow kroeung paste\\n2 tbsp prahok, strained with warm water\\n4 cups thick coconut milk & 2 cups thin coconut milk\\n2 tbsp fish sauce & 1 tbsp palm sugar\\nGarnishes: shredded banana blossom, cucumber, mint leaves, water spinach stems","steps_en":"1. Boil fish fillets with salt; debone and pound fish meat together with kroeung in a wooden mortar until smooth.\\n2. In a clay pot, simmer thin coconut milk with strained prahok and pounded fish-kroeung paste for 20 minutes.\\n3. Add thick coconut milk, fish sauce, and palm sugar. Simmer gently on low heat without boiling over.\\n4. Portion fresh rice noodles into deep bowls and pour hot golden green fish gravy over the top.\\n5. Serve with shredded banana blossom, cucumber julienne, and fresh wild mint.","source_en":"Psar Nath morning market"}, 
 {"id":"69007520-6e03-4845-a5ba-25e2f6051ff7","title":"ប្រហុកខ្ទិះ","title_en":"Prahok Ktis","ingredients":"សាច់ជ្រូកបីជាន់ ឬសាច់ជ្រូកចិញ្ច្រាំមានខ្លាញ់ ២៥០ ក្រាម\\nប្រហុកចិញ្ច្រាំម៉ត់ ២ ស្លាបព្រា\\nគ្រឿងលឿង ៣ ស្លាបព្រា\\nខ្ទិះដូងខាប់ ១ ពែងកន្លះ\\nត្រប់ពងកណ្ដុរ ១ ស្លាបព្រា\\nស្ករត្នោត ១ ស្លាបព្រា និងទឹកត្រី ១ ស្លាបព្រា\\nម្ទេសព្រិចស្រស់ចិតស្ដើង\\nបន្លែស្រស់ (ស្ពៃក្តោប ត្រសក់ ត្រប់ សណ្ដែកកួរ)","steps":"1. ក្នុងឆ្នាំង លីងសាច់ជ្រូកចិញ្ច្រាំលើភ្លើងមធ្យម រហូតចេញខ្លាញ់។\\n2. ដាក់គ្រឿងលឿង និងប្រហុកចិញ្ច្រាំចូល ឆារហូតក្រអូប និងមានពណ៌មាស។\\n3. ចាក់ខ្ទិះដូង និងត្រប់ពងកណ្ដុរចូល ដាំលើភ្លើងតិចរហូតប្រេងឡើងលើ និងទឹកខាប់។\\n4. ប្រុងរសជាតិដោយស្ករត្នោត និងម្ទេសចិត ឱ្យរសជាតិប្រហុក និងខ្ទិះដូងស្មើគ្នា។\\n5. ដួសដាក់ចានទឹកជ្រលក់ រួចបរិភោគក្តៅៗ ជាមួយចានបន្លែស្រស់តាមរដូវ។","source":"តុបាយគ្រួសារក្រុងបាត់ដំបង","photo_url":"/src/assets/prahok-ktis.jpg","created_at":"2026-09-25T07:24:58.377035+00:00","owner":"c6246f4b-8e45-4914-bca8-7ac865d4330f","status":"published","ingredients_en":"250g pork belly or minced pork with fat\\n2 tbsp prahok, finely chopped\\n3 tbsp yellow kroeung paste\\n1.5 cups thick coconut cream\\n1 tbsp pea eggplants (mak keuk)\\n1 tbsp palm sugar & 1 tbsp fish sauce\\nSliced fresh bird''s eye chilies\\nCrisp raw vegetables (cabbage, cucumber, raw eggplant, long beans)","steps_en":"1. In a saucepan, render minced pork belly over medium heat until fat releases.\\n2. Add yellow kroeung paste and chopped prahok, frying until fragrant and golden.\\n3. Pour in coconut cream and pea eggplants; simmer over low heat until oil separates and dip thickens.\\n4. Season with palm sugar and sliced chilies to balance savory prahok and creamy coconut milk.\\n5. Transfer to a dipping bowl and serve warm with a platter of crisp seasonal raw vegetables.","source_en":"Battambang town family tables"}, 
 {"id":"d6af4909-d64b-43cb-8f56-0d67c77563c6","title":"អាម៉ុកត្រី","title_en":"Amok Trey","ingredients":"សាច់ត្រីទឹកសាប ចិញ្ច្រាំជាដុំៗ ៤០០ ក្រាម\\nគ្រឿងលឿង ៤ ស្លាបព្រា\\nខ្ទិះដូង ១ ពែងកន្លះ\\nពងមាន់ ១ គ្រាប់ វាយឱ្យរលាយ\\nប្រហុកច្រោះ ១ ស្លាបព្រា\\nទឹកត្រី ១ ស្លាបព្រា និងស្ករត្នោត ១ ស្លាបព្រាកាហ្វេ\\nស្លឹកគ្រញូងចិតជាចំណិត ១ ពែង\\nកន្ធោងស្លឹកចេក សម្រាប់ចំហុយ","steps":"1. វាយលាយគ្រឿងលឿង ខ្ទិះដូង ពងមាន់ ប្រហុក ទឹកត្រី និងស្ករត្នោតឱ្យរលាយសព្វគ្នា។\\n2. ច្រកសាច់ត្រីចូលក្នុងល្បាយខ្ទិះដូងគ្រឿង រួចលាយថ្នមៗ។\\n3. ដាក់ស្លឹកគ្រញូងចិតនៅបាតកន្ធោងស្លឹកចេក។\\n4. ដួសល្បាយត្រីចាក់ចូលកន្ធោងនីមួយៗ រួចចំហុយលើទឹកពុះរយៈពេល ២៥ នាទី រហូតកកជាប់។\\n5. ចាក់ខ្ទិះដូងបន្តិចពីលើ រួចដាក់ស្លឹកក្រូចសើចចិតស្ដើង មុនពេលបរិភោគ។","source":"ផ្ទះបាយតាមមាត់ទន្លេសង្កែ","photo_url":"/src/assets/amok-trey.jpg","created_at":"2026-09-25T07:24:58.377035+00:00","owner":"c6246f4b-8e45-4914-bca8-7ac865d4330f","status":"published","ingredients_en":"400g freshwater fish fillets, cubed\\n4 tbsp yellow kroeung paste\\n1.5 cups coconut cream\\n1 egg, beaten\\n1 tbsp prahok, strained\\n1 tbsp fish sauce & 1 tsp palm sugar\\n1 cup sliced noni leaves (slok kror gney) or Swiss chard\\nBanana leaf square cups (Kanthong) for steaming","steps_en":"1. Whisk yellow kroeung, coconut cream, beaten egg, prahok, fish sauce, and palm sugar into a smooth custard mixture.\\n2. Fold fish cubes gently into the coconut kroeung mixture.\\n3. Line the bottom of folded banana leaf cups with sliced noni leaves.\\n4. Spoon fish custard into each cup and steam over boiling water for 25 minutes until set.\\n5. Top with a drizzle of coconut cream and slivered kaffir lime leaf before serving.","source_en":"Sangkae riverside kitchens"}]');

insert into public.reviewers (user_id) overriding system value select user_id from json_populate_recordset(null::public.reviewers, '[{"user_id":"c6246f4b-8e45-4914-bca8-7ac865d4330f"}]');

alter table public.entries add constraint check_entries_title CHECK (((title IS NOT NULL) AND (title = TRIM(BOTH FROM title)) AND ((char_length(TRIM(BOTH FROM title)) >= 2) AND (char_length(TRIM(BOTH FROM title)) <= 120)) AND (title ~ '[\u1780-\u17FF]'::text))) NOT VALID;
alter table public.entries add constraint check_entries_title_en CHECK (((title_en IS NULL) OR ((title_en = TRIM(BOTH FROM title_en)) AND ((char_length(TRIM(BOTH FROM title_en)) >= 0) AND (char_length(TRIM(BOTH FROM title_en)) <= 100)) AND (title_en ~ '^[a-zA-Z0-9\s.,''()\-&!?]*$'::text)))) NOT VALID;
alter table public.entries add constraint check_entries_ingredients CHECK (((ingredients IS NOT NULL) AND (ingredients = TRIM(BOTH FROM ingredients)) AND ((char_length(TRIM(BOTH FROM ingredients)) >= 10) AND (char_length(TRIM(BOTH FROM ingredients)) <= 2000)))) NOT VALID;
alter table public.entries add constraint check_entries_steps CHECK (((steps IS NOT NULL) AND (steps = TRIM(BOTH FROM steps)) AND ((char_length(TRIM(BOTH FROM steps)) >= 20) AND (char_length(TRIM(BOTH FROM steps)) <= 3000)))) NOT VALID;
alter table public.entries add constraint check_entries_source CHECK (((source IS NULL) OR ((source = TRIM(BOTH FROM source)) AND ((char_length(TRIM(BOTH FROM source)) >= 0) AND (char_length(TRIM(BOTH FROM source)) <= 150))))) NOT VALID;
alter table public.entries add constraint entries_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'published'::text, 'returned'::text]))) NOT VALID;
alter table public.entries add constraint check_entries_ingredients_en CHECK (((ingredients_en IS NULL) OR (char_length(ingredients_en) <= 2000))) NOT VALID;
alter table public.entries add constraint check_entries_steps_en CHECK (((steps_en IS NULL) OR (char_length(steps_en) <= 3000))) NOT VALID;
alter table public.entries add constraint check_entries_source_en CHECK (((source_en IS NULL) OR (char_length(source_en) <= 150))) NOT VALID;
alter table public.entries add constraint entries_owner_fkey FOREIGN KEY (owner) REFERENCES auth.users(id) NOT VALID;
alter table public.notes add constraint notes_owner_fkey FOREIGN KEY (owner) REFERENCES auth.users(id) ON DELETE CASCADE NOT VALID;
alter table public.reviewers add constraint reviewers_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) NOT VALID;

alter table public.entries enable row level security;
alter table public.notes enable row level security;
alter table public.reviewers enable row level security;

drop policy if exists "anyone can read published entries" on public.entries;
create policy "anyone can read published entries" on public.entries as PERMISSIVE for SELECT to public
  using (((status = 'published'::text) OR (( SELECT auth.uid() AS uid) = owner) OR ( SELECT is_reviewer() AS is_reviewer)));

drop policy if exists "owner delete their own entries" on public.entries;
create policy "owner delete their own entries" on public.entries as PERMISSIVE for DELETE to public
  using ((auth.uid() = owner));

drop policy if exists "owner edit their own entries" on public.entries;
create policy "owner edit their own entries" on public.entries as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = owner))
  with check (((( SELECT auth.uid() AS uid) = owner) AND ((status = 'pending'::text) OR ( SELECT is_reviewer() AS is_reviewer))));

drop policy if exists "owners add their own entries" on public.entries;
create policy "owners add their own entries" on public.entries as PERMISSIVE for INSERT to authenticated
  with check (((( SELECT auth.uid() AS uid) = owner) AND (status = 'pending'::text)));

drop policy if exists "Allow owners to delete own notes" on public.notes;
create policy "Allow owners to delete own notes" on public.notes as PERMISSIVE for DELETE to public
  using ((auth.uid() = owner));

drop policy if exists "Allow public insert to notes" on public.notes;
create policy "Allow public insert to notes" on public.notes as PERMISSIVE for INSERT to public
  with check (true);

drop policy if exists "Allow public read access to notes" on public.notes;
create policy "Allow public read access to notes" on public.notes as PERMISSIVE for SELECT to public
  using (true);

drop policy if exists "contributors delete their own photos" on storage.objects;
create policy "contributors delete their own photos" on storage.objects as PERMISSIVE for DELETE to authenticated
  using (((bucket_id = 'photos'::text) AND ((storage.foldername(name))[1] = ( SELECT (auth.uid())::text AS uid))));

drop policy if exists "contributors upload into their own folder" on storage.objects;
create policy "contributors upload into their own folder" on storage.objects as PERMISSIVE for INSERT to authenticated
  with check (((bucket_id = 'photos'::text) AND ((storage.foldername(name))[1] = ( SELECT (auth.uid())::text AS uid))));

revoke all on table public.entries from anon, authenticated;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.entries to anon;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.entries to authenticated;
revoke all on table public.notes from anon, authenticated;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.notes to anon;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.notes to authenticated;
revoke all on table public.reviewers from anon, authenticated;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.reviewers to anon;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.reviewers to authenticated;

revoke all on function is_reviewer() from public, anon, authenticated;
grant execute on function is_reviewer() to public;
grant execute on function is_reviewer() to anon;
grant execute on function is_reviewer() to authenticated;
revoke all on function review_entry(uuid,text) from public, anon, authenticated;
grant execute on function review_entry(uuid,text) to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('photos', 'photos', 't', '5242880', '{image/jpeg,image/png,image/webp}') on conflict (id) do nothing;

commit;