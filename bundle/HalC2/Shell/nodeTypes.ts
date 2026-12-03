// The MC's core node types at HAL-C2 01c608f6a5, read from
// apps/server-ex/lib/hal_c2/flows/nodes/ by scripts/vendor-hal-c2.mjs. Generated: do not edit.

// A socket a node takes a value at.
export interface Input {
    readonly id: string;
    readonly label: string;
    readonly type: string;
    readonly optional: boolean;
}
// A socket a node gives a value at.
export interface Output {
    readonly id: string;
    readonly label: string;
    readonly type: string;
}
// A setting of a node, as the inspector edits it.
export interface Setting {
    readonly key: string;
    readonly label: string;
    readonly type: string;
    readonly description?: string;
    readonly default?: string | number;
}
// A node type, as FlowsController lists it.
export interface NodeSpec {
    readonly type: string;
    readonly label: string;
    readonly description: string;
    readonly category: string;
    readonly role: string;
    readonly inputs: readonly Input[];
    readonly outputs: readonly Output[];
    readonly config: readonly Setting[];
    readonly permissions: readonly string[];
}

export const all: readonly NodeSpec[] = [
 {
  "inputs": [
   {
    "id": "requests",
    "label": "Requests",
    "type": "list",
    "optional": false
   }
  ],
  "outputs": [
   {
    "id": "answers",
    "label": "Answers",
    "type": "json"
   },
   {
    "id": "identities",
    "label": "Who it signed in as",
    "type": "json"
   }
  ],
  "config": [
   {
    "key": "connections",
    "label": "AWS connections",
    "type": "list",
    "description": "The AWS connections it may read with, by id."
   },
   {
    "key": "ops",
    "label": "Operations",
    "type": "list",
    "description": "The read-only operations it may ask."
   }
  ],
  "permissions": [],
  "type": "aws.billing",
  "label": "AWS Cost Explorer",
  "description": "Reads AWS costs, forecasts, anomalies and budgets with the AWS connections it was granted.",
  "category": "read",
  "role": "step"
 },
 {
  "inputs": [
   {
    "id": "text",
    "label": "Text",
    "type": "text",
    "optional": false
   }
  ],
  "outputs": [],
  "config": [
   {
    "key": "channel",
    "label": "Channel",
    "type": "text"
   }
  ],
  "permissions": [],
  "type": "slack.post",
  "label": "Post to Slack",
  "description": "Posts the text to a Slack channel.",
  "category": "effect",
  "role": "sink"
 },
 {
  "inputs": [
   {
    "id": "text",
    "label": "Text",
    "type": "text",
    "optional": false
   },
   {
    "id": "page",
    "label": "Page",
    "type": "page",
    "optional": true
   }
  ],
  "outputs": [],
  "config": [
   {
    "key": "spaceId",
    "label": "Space",
    "type": "text"
   },
   {
    "key": "pageId",
    "label": "Page",
    "type": "text"
   }
  ],
  "permissions": [],
  "type": "page.write",
  "label": "Write a page",
  "description": "Writes the text into a Space page.",
  "category": "effect",
  "role": "sink"
 },
 {
  "inputs": [
   {
    "id": "value",
    "label": "Value",
    "type": "any",
    "optional": false
   }
  ],
  "outputs": [],
  "config": [
   {
    "key": "topic",
    "label": "Topic",
    "type": "text"
   }
  ],
  "permissions": [],
  "type": "topic.publish",
  "label": "Publish",
  "description": "Publishes the value on a topic clients watch.",
  "category": "effect",
  "role": "sink"
 },
 {
  "inputs": [
   {
    "id": "variables",
    "label": "Variables",
    "type": "any",
    "optional": true
   }
  ],
  "outputs": [
   {
    "id": "text",
    "label": "Text",
    "type": "text"
   }
  ],
  "config": [
   {
    "key": "template",
    "label": "Template",
    "type": "longText"
   }
  ],
  "permissions": [],
  "type": "text.template",
  "label": "Template",
  "description": "Writes text, filling in {{names}} from its variables.",
  "category": "transform",
  "role": "step"
 },
 {
  "inputs": [
   {
    "id": "prompt",
    "label": "Prompt",
    "type": "text",
    "optional": false
   }
  ],
  "outputs": [
   {
    "id": "text",
    "label": "Answer",
    "type": "text"
   },
   {
    "id": "thread",
    "label": "Thread",
    "type": "thread"
   }
  ],
  "config": [
   {
    "key": "projectId",
    "label": "Project",
    "type": "text"
   }
  ],
  "permissions": [],
  "type": "agent.run",
  "label": "Agent",
  "description": "Starts a thread with the prompt and passes on the agent's answer.",
  "category": "ai",
  "role": "step"
 },
 {
  "inputs": [
   {
    "id": "prompt",
    "label": "Prompt",
    "type": "text",
    "optional": false
   }
  ],
  "outputs": [
   {
    "id": "image",
    "label": "Image",
    "type": "image"
   }
  ],
  "config": [
   {
    "key": "spaceId",
    "label": "Space",
    "type": "text"
   }
  ],
  "permissions": [],
  "type": "image.generate",
  "label": "Make an image",
  "description": "Makes an image from the prompt and keeps it in a Space.",
  "category": "ai",
  "role": "step"
 },
 {
  "inputs": [],
  "outputs": [
   {
    "id": "value",
    "label": "Value",
    "type": "any"
   }
  ],
  "config": [
   {
    "key": "key",
    "label": "Key",
    "type": "text"
   },
   {
    "key": "default",
    "label": "When unset",
    "type": "text"
   }
  ],
  "permissions": [],
  "type": "state.read",
  "label": "Read state",
  "description": "Reads a value the flow kept from an earlier run.",
  "category": "read",
  "role": "step"
 },
 {
  "inputs": [
   {
    "id": "value",
    "label": "Value",
    "type": "any",
    "optional": false
   }
  ],
  "outputs": [],
  "config": [
   {
    "key": "key",
    "label": "Key",
    "type": "text",
    "default": "last"
   }
  ],
  "permissions": [],
  "type": "state.write",
  "label": "Write state",
  "description": "Keeps a value for the flow's later runs.",
  "category": "effect",
  "role": "sink"
 },
 {
  "inputs": [],
  "outputs": [
   {
    "id": "value",
    "label": "Value",
    "type": "any"
   }
  ],
  "config": [
   {
    "key": "key",
    "label": "Key",
    "type": "text"
   }
  ],
  "permissions": [],
  "type": "setting",
  "label": "Setting",
  "description": "Reads one of the settings of the plugin that ships the flow.",
  "category": "read",
  "role": "step"
 },
 {
  "inputs": [],
  "outputs": [
   {
    "id": "event",
    "label": "Event",
    "type": "event"
   }
  ],
  "config": [],
  "permissions": [],
  "type": "trigger.manual",
  "label": "Run by hand",
  "description": "Starts the flow when you run it.",
  "category": "trigger",
  "role": "source"
 },
 {
  "inputs": [],
  "outputs": [
   {
    "id": "event",
    "label": "Event",
    "type": "event"
   }
  ],
  "config": [
   {
    "key": "everyMinutes",
    "label": "Every (minutes)",
    "type": "number",
    "default": 60
   }
  ],
  "permissions": [],
  "type": "trigger.schedule",
  "label": "On a schedule",
  "description": "Starts the flow every so many minutes while it is on.",
  "category": "trigger",
  "role": "source"
 },
 {
  "inputs": [],
  "outputs": [
   {
    "id": "message",
    "label": "Message",
    "type": "slackMessage"
   },
   {
    "id": "text",
    "label": "Text",
    "type": "text"
   }
  ],
  "config": [
   {
    "key": "channel",
    "label": "Channel",
    "type": "text",
    "description": "Only mentions in this channel. Empty hears every channel."
   }
  ],
  "permissions": [],
  "type": "trigger.slack",
  "label": "Slack mention",
  "description": "Starts the flow when someone mentions the bot in Slack.",
  "category": "trigger",
  "role": "source"
 },
 {
  "inputs": [],
  "outputs": [
   {
    "id": "arguments",
    "label": "Arguments",
    "type": "json"
   }
  ],
  "config": [
   {
    "key": "name",
    "label": "Tool name",
    "type": "text"
   },
   {
    "key": "description",
    "label": "What it does",
    "type": "longText"
   },
   {
    "key": "arguments",
    "label": "Arguments",
    "type": "list",
    "description": "The names of the text arguments the tool takes."
   }
  ],
  "permissions": [],
  "type": "trigger.mcpTool",
  "label": "Tool for agents",
  "description": "Offers agents a tool; a call starts the flow with its arguments.",
  "category": "trigger",
  "role": "source"
 },
 {
  "inputs": [
   {
    "id": "value",
    "label": "Answer",
    "type": "any",
    "optional": false
   }
  ],
  "outputs": [],
  "config": [],
  "permissions": [],
  "type": "tool.answer",
  "label": "Tool answer",
  "description": "Answers the agent that called the flow's tool.",
  "category": "control",
  "role": "sink"
 }
];
