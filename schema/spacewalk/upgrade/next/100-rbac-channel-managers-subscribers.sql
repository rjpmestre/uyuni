--
-- Copyright (c) 2026 SUSE LLC
--
-- This software is licensed to you under the GNU General Public License,
-- version 2 (GPLv2). There is NO WARRANTY for this software, express or
-- implied, including the implied warranties of MERCHANTABILITY or FITNESS
-- FOR A PARTICULAR PURPOSE. You should have received a copy of GPLv2
-- along with this software; if not, see
-- http://www.gnu.org/licenses/old-licenses/gpl-2.0.txt.
--

INSERT INTO access.namespace (namespace, access_mode, description)
    SELECT 'software.details.subscribers', 'R', NULL
    WHERE NOT EXISTS (SELECT 1 FROM access.namespace WHERE namespace = 'software.details.subscribers' AND access_mode = 'R');

INSERT INTO access.namespace (namespace, access_mode, description)
    SELECT 'software.details.subscribers', 'W', NULL
    WHERE NOT EXISTS (SELECT 1 FROM access.namespace WHERE namespace = 'software.details.subscribers' AND access_mode = 'W');

INSERT INTO access.namespace (namespace, access_mode, description)
    SELECT 'software.manage.managers', 'R', NULL
    WHERE NOT EXISTS (SELECT 1 FROM access.namespace WHERE namespace = 'software.manage.managers' AND access_mode = 'R');

INSERT INTO access.namespace (namespace, access_mode, description)
    SELECT 'software.manage.subscribers', 'R', NULL
    WHERE NOT EXISTS (SELECT 1 FROM access.namespace WHERE namespace = 'software.manage.subscribers' AND access_mode = 'R');

INSERT INTO access.namespace (namespace, access_mode, description)
    SELECT 'software.manage.subscribers', 'W', NULL
    WHERE NOT EXISTS (SELECT 1 FROM access.namespace WHERE namespace = 'software.manage.subscribers' AND access_mode = 'W');

INSERT INTO access.endpoint (class_method, endpoint, http_method, scope, auth_required)
    SELECT '', '/channels/manage/Subscribers.do', 'GET', 'W', True
    WHERE NOT EXISTS (SELECT 1 FROM access.endpoint WHERE endpoint = '/channels/manage/Subscribers.do' AND http_method = 'GET');

INSERT INTO access.endpoint (class_method, endpoint, http_method, scope, auth_required)
    SELECT '', '/channels/manage/Subscribers.do', 'POST', 'W', True
    WHERE NOT EXISTS (SELECT 1 FROM access.endpoint WHERE endpoint = '/channels/manage/Subscribers.do' AND http_method = 'POST');

-- Admit readers for both HTTP methods; the actions enforce modification permissions.
INSERT INTO access.endpointNamespace (namespace_id, endpoint_id)
    SELECT ns.id, ep.id FROM access.namespace ns, access.endpoint ep
    WHERE ns.namespace = 'software.details.subscribers' AND ns.access_mode = 'R'
    AND ep.endpoint = '/channels/Subscribers.do' AND ep.http_method IN ('GET', 'POST')
    AND ep.scope = 'W'
    ON CONFLICT DO NOTHING;

INSERT INTO access.endpointNamespace (namespace_id, endpoint_id)
    SELECT ns.id, ep.id FROM access.namespace ns, access.endpoint ep
    WHERE ns.namespace = 'software.manage.managers' AND ns.access_mode = 'R'
    AND ep.endpoint = '/channels/manage/Managers.do' AND ep.http_method IN ('GET', 'POST')
    AND ep.scope = 'W'
    ON CONFLICT DO NOTHING;

INSERT INTO access.endpointNamespace (namespace_id, endpoint_id)
    SELECT ns.id, ep.id FROM access.namespace ns, access.endpoint ep
    WHERE ns.namespace = 'software.manage.subscribers' AND ns.access_mode = 'R'
    AND ep.endpoint = '/channels/manage/Subscribers.do' AND ep.http_method IN ('GET', 'POST')
    AND ep.scope = 'W'
    ON CONFLICT DO NOTHING;

DELETE FROM access.endpointNamespace
WHERE namespace_id IN (
    SELECT id FROM access.namespace
    WHERE namespace = 'software.manage.managers' AND access_mode = 'W'
)
AND endpoint_id IN (
    SELECT id FROM access.endpoint
    WHERE endpoint = '/channels/manage/Managers.do'
    AND http_method IN ('GET', 'POST')
    AND scope = 'W'
);

-- Permit viewing to all access groups.
INSERT INTO access.accessGroupNamespace
    SELECT ag.id, ns.id
    FROM access.accessGroup ag, access.namespace ns
    WHERE ns.namespace IN (
        'software.details.managers',
        'software.details.subscribers',
        'software.manage.managers',
        'software.manage.subscribers'
    )
    AND ns.access_mode = 'R'
    ON CONFLICT DO NOTHING;

-- Permit modification to the built-in channel administrator group.
INSERT INTO access.accessGroupNamespace
    SELECT ag.id, ns.id
    FROM access.accessGroup ag, access.namespace ns
    WHERE ag.org_id IS NULL
    AND ag.label = 'channel_admin'
    AND ns.namespace IN (
        'software.details.managers',
        'software.details.subscribers',
        'software.manage.managers',
        'software.manage.subscribers'
    )
    AND ns.access_mode = 'W'
    ON CONFLICT DO NOTHING;

-- Remove legacy default write grants, preserving custom-group and direct-user grants.
DELETE FROM access.accessGroupNamespace
WHERE namespace_id IN (
    SELECT id FROM access.namespace
    WHERE namespace IN (
        'software.details.managers',
        'software.details.subscribers'
    )
    AND access_mode = 'W'
)
AND group_id IN (
    SELECT id FROM access.accessGroup
    WHERE org_id IS NULL
    AND label <> 'channel_admin'
);
