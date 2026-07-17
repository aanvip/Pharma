/*
  Customer Intelligence CRM foundation

  Adds segmentation for the three requested databases, multiple contact people,
  meeting notes, and a provider-neutral enrichment queue. API credentials remain
  server-side and are never stored in browser-accessible tables.
*/

ALTER TABLE public.crm_contacts
  ADD COLUMN IF NOT EXISTS database_segment text NOT NULL DEFAULT 'existing',
  ADD COLUMN IF NOT EXISTS linkedin_url text,
  ADD COLUMN IF NOT EXISTS apollo_organization_id text,
  ADD COLUMN IF NOT EXISTS enrichment_status text NOT NULL DEFAULT 'not_requested',
  ADD COLUMN IF NOT EXISTS enrichment_last_run_at timestamptz;

ALTER TABLE public.crm_contacts
  DROP CONSTRAINT IF EXISTS crm_contacts_database_segment_check;
ALTER TABLE public.crm_contacts
  ADD CONSTRAINT crm_contacts_database_segment_check
  CHECK (database_segment IN ('existing', 'indonesia_universe', 'target_prospect'));

ALTER TABLE public.crm_contacts
  DROP CONSTRAINT IF EXISTS crm_contacts_enrichment_status_check;
ALTER TABLE public.crm_contacts
  ADD CONSTRAINT crm_contacts_enrichment_status_check
  CHECK (enrichment_status IN ('not_requested', 'queued', 'processing', 'completed', 'failed', 'needs_review'));

CREATE INDEX IF NOT EXISTS idx_crm_contacts_database_segment
  ON public.crm_contacts(database_segment);

CREATE TABLE IF NOT EXISTS public.crm_contact_people (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  crm_contact_id uuid NOT NULL REFERENCES public.crm_contacts(id) ON DELETE CASCADE,
  full_name text NOT NULL,
  designation text,
  department text,
  email text,
  phone text,
  whatsapp text,
  linkedin_url text,
  is_primary boolean NOT NULL DEFAULT false,
  source text,
  notes text,
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_crm_contact_people_contact
  ON public.crm_contact_people(crm_contact_id);

CREATE TABLE IF NOT EXISTS public.crm_customer_meetings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  crm_contact_id uuid NOT NULL REFERENCES public.crm_contacts(id) ON DELETE CASCADE,
  meeting_date timestamptz NOT NULL,
  meeting_type text NOT NULL DEFAULT 'other',
  attendees text[] NOT NULL DEFAULT '{}',
  location text,
  summary text,
  notes text,
  next_steps text,
  follow_up_date date,
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_crm_customer_meetings_contact_date
  ON public.crm_customer_meetings(crm_contact_id, meeting_date DESC);

CREATE TABLE IF NOT EXISTS public.crm_enrichment_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  crm_contact_id uuid NOT NULL REFERENCES public.crm_contacts(id) ON DELETE CASCADE,
  provider text NOT NULL DEFAULT 'apollo',
  status text NOT NULL DEFAULT 'queued',
  requested_fields text[] NOT NULL DEFAULT ARRAY['people', 'emails', 'phones'],
  provider_reference text,
  result jsonb,
  error_message text,
  requested_by uuid REFERENCES auth.users(id),
  requested_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz
);

CREATE INDEX IF NOT EXISTS idx_crm_enrichment_requests_status
  ON public.crm_enrichment_requests(status, requested_at);

ALTER TABLE public.crm_contact_people ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.crm_customer_meetings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.crm_enrichment_requests ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated users can view CRM contact people" ON public.crm_contact_people;
CREATE POLICY "Authenticated users can view CRM contact people"
  ON public.crm_contact_people FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS "Authenticated users can manage CRM contact people" ON public.crm_contact_people;
CREATE POLICY "Authenticated users can manage CRM contact people"
  ON public.crm_contact_people FOR ALL TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Authenticated users can view CRM meetings" ON public.crm_customer_meetings;
CREATE POLICY "Authenticated users can view CRM meetings"
  ON public.crm_customer_meetings FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS "Authenticated users can manage CRM meetings" ON public.crm_customer_meetings;
CREATE POLICY "Authenticated users can manage CRM meetings"
  ON public.crm_customer_meetings FOR ALL TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Authenticated users can view enrichment requests" ON public.crm_enrichment_requests;
CREATE POLICY "Authenticated users can view enrichment requests"
  ON public.crm_enrichment_requests FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS "Authenticated users can create enrichment requests" ON public.crm_enrichment_requests;
CREATE POLICY "Authenticated users can create enrichment requests"
  ON public.crm_enrichment_requests FOR INSERT TO authenticated WITH CHECK (requested_by = auth.uid());
