BEGIN;

-- The initial MyBOS foundation used the generic table name `roles`,
-- which conflicts with NocoBase system tables. Preserve its data under
-- an application-specific name and free `roles` for NocoBase.
ALTER TABLE IF EXISTS user_roles
  DROP CONSTRAINT IF EXISTS user_roles_role_id_fkey;

DO $$
BEGIN
  IF to_regclass('public.user_roles') IS NOT NULL
     AND to_regclass('public.mybos_user_roles') IS NULL THEN
    ALTER TABLE public.user_roles RENAME TO mybos_user_roles;
  END IF;
END $$;

DO $$
BEGIN
  IF to_regclass('public.roles') IS NOT NULL
     AND to_regclass('public.mybos_roles') IS NULL THEN
    ALTER TABLE public.roles RENAME TO mybos_roles;
  END IF;
END $$;

ALTER TABLE IF EXISTS mybos_user_roles
  ADD CONSTRAINT mybos_user_roles_role_id_fkey
  FOREIGN KEY (role_id) REFERENCES mybos_roles(id) ON DELETE CASCADE;

COMMIT;
