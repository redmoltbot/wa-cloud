-- Conversations — mirrors ConversationRecord from Kapso API
create table conversations (
  id                    text primary key,           -- Kapso/WhatsApp conversation ID
  phone_number          text        not null,
  phone_number_id       text        not null,       -- PHONE_NUMBER_ID from env
  status                text        not null default 'active', -- active | ended | unknown
  contact_name          text,
  messages_count        integer     not null default 0,
  last_message_content  text,
  last_message_direction text,                      -- inbound | outbound
  last_message_type     text,
  last_active_at        timestamptz,
  metadata              jsonb       not null default '{}',
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

-- Messages — mirrors the transformed MetaMessage from Kapso API
create table messages (
  id                     text primary key,           -- WhatsApp message ID
  conversation_id        text        not null references conversations(id) on delete cascade,
  direction              text        not null,        -- inbound | outbound
  content                text        not null default '',
  message_type           text        not null,        -- text | image | video | audio | document | sticker | reaction | interactive | template
  status                 text,                        -- sent | delivered | read | failed
  phone_number           text,
  has_media              boolean     not null default false,
  media_id               text,                        -- WhatsApp media ID
  media_url              text,
  media_filename         text,
  media_content_type     text,
  media_byte_size        integer,
  reaction_emoji         text,
  reacted_to_message_id  text,
  caption                text,
  metadata               jsonb       not null default '{}',
  sent_at                timestamptz not null,        -- original WhatsApp message timestamp
  created_at             timestamptz not null default now()
);

-- Indexes for common query patterns
create index conversations_phone_number_id_idx on conversations(phone_number_id);
create index conversations_status_idx on conversations(status);
create index conversations_last_active_at_idx on conversations(last_active_at desc);
create index messages_conversation_id_idx on messages(conversation_id);
create index messages_sent_at_idx on messages(sent_at desc);
create index messages_direction_idx on messages(direction);

-- Keep updated_at current on conversations
create or replace function update_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger conversations_updated_at
  before update on conversations
  for each row execute function update_updated_at();
