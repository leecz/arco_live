defmodule ArcoLive.Storybook.Input do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_input/1
  def container, do: {:div, class: "ar-storybook-input-catalog"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          name: "username",
          label: "Username",
          hint: "Use 3–12 letters or numbers.",
          placeholder: "Enter your username",
          autocomplete: "username"
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "mini 24px、small 28px、default 32px、large 36px",
        variations:
          for size <- ArcoLive.Input.input_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "size_#{size}",
                label: String.capitalize(size),
                size: size,
                value: "Arco Design"
              }
            }
          end
      },
      %VariationGroup{
        id: :native_types,
        description: "原生 HTML type 与视觉 status 分离",
        variations:
          for type <- ArcoLive.Input.input_types() do
            %Variation{
              id: String.to_atom(type),
              attributes: %{
                name: "type_#{type}",
                label: String.capitalize(type),
                type: type,
                placeholder: "Enter #{type}"
              }
            }
          end
      },
      %VariationGroup{
        id: :statuses,
        description: "warning/error 状态与可访问错误消息",
        variations: [
          %Variation{
            id: :warning,
            attributes: %{
              name: "warning",
              label: "Warning",
              status: "warning",
              value: "Check this value"
            }
          },
          %Variation{
            id: :error,
            attributes: %{
              name: "error",
              label: "Error",
              status: "error",
              value: "Invalid value"
            }
          },
          %Variation{
            id: :error_message,
            attributes: %{
              name: "email_error",
              label: "Email",
              type: "email",
              value: "invalid-email",
              error: "Enter a valid email address.",
              hint: "Use your work email."
            }
          },
          %Variation{
            id: :hidden_error_message,
            attributes: %{
              name: "hidden_error",
              label: "Error without message",
              error: "Invalid",
              show_error_message: false,
              hint: "The visual state remains visible."
            }
          }
        ]
      },
      %VariationGroup{
        id: :states,
        description: "必填、禁用、只读和加载状态",
        variations: [
          %Variation{
            id: :required,
            attributes: %{
              name: "required",
              label: "Required field",
              required: true,
              placeholder: "Required"
            }
          },
          %Variation{
            id: :required_without_indicator,
            attributes: %{
              name: "required_no_indicator",
              label: "Required without asterisk",
              required: true,
              show_required: false
            }
          },
          %Variation{
            id: :disabled_empty,
            attributes: %{
              name: "disabled_empty",
              label: "Disabled",
              disabled: true,
              placeholder: "Unavailable"
            }
          },
          %Variation{
            id: :disabled_filled,
            attributes: %{
              name: "disabled_filled",
              label: "Disabled with value",
              disabled: true,
              value: "hello@example.com"
            }
          },
          %Variation{
            id: :readonly,
            attributes: %{
              name: "readonly",
              label: "Readonly",
              readonly: true,
              value: "Read-only value"
            }
          },
          %Variation{
            id: :loading,
            attributes: %{
              name: "loading",
              label: "Loading",
              loading: true,
              value: "Searching"
            }
          }
        ]
      },
      %VariationGroup{
        id: :prefix_and_suffix,
        description: "输入框内部的前缀与后缀",
        variations: [
          %Variation{
            id: :prefix,
            attributes: %{name: "prefix", label: "Prefix", placeholder: "Username"},
            slots: ["<:prefix><.ar_icon name=\"user\" /></:prefix>"]
          },
          %Variation{
            id: :suffix,
            attributes: %{name: "suffix", label: "Suffix", placeholder: "Search"},
            slots: ["<:suffix><.ar_icon name=\"search\" /></:suffix>"]
          },
          %Variation{
            id: :both,
            attributes: %{
              name: "both",
              label: "Prefix and suffix",
              value: "Arco",
              allow_clear: true
            },
            slots: [
              """
              <:prefix><.ar_icon name="user" /></:prefix>
              <:suffix><.ar_icon name="info_circle" /></:suffix>
              """
            ]
          }
        ]
      },
      %VariationGroup{
        id: :addons,
        description: "与输入框连接的前置、后置标签",
        variations: [
          %Variation{
            id: :before,
            attributes: %{name: "phone", label: "Phone", placeholder: "Phone number"},
            slots: ["<:addon_before>+86</:addon_before>"]
          },
          %Variation{
            id: :after,
            attributes: %{name: "amount", label: "Amount", placeholder: "Enter amount"},
            slots: ["<:addon_after>RMB</:addon_after>"]
          },
          %Variation{
            id: :both,
            attributes: %{name: "host", label: "Website", placeholder: "example"},
            slots: [
              """
              <:addon_before>https://</:addon_before>
              <:addon_after>.com</:addon_after>
              """
            ]
          },
          %Variation{
            id: :with_prefix_and_clear,
            attributes: %{
              name: "full_host",
              label: "Combined addons",
              value: "arco",
              allow_clear: true
            },
            slots: [
              """
              <:addon_before>https://</:addon_before>
              <:prefix>www.</:prefix>
              <:addon_after>.com</:addon_after>
              """
            ]
          }
        ]
      },
      %Variation{
        id: :clearable,
        description: "本地清空会派发 input/change，并保留焦点",
        attributes: %{
          name: "clearable",
          label: "Clearable",
          value: "Clear this value",
          allow_clear: true,
          "phx-change": "validate"
        }
      },
      %Variation{
        id: :server_clear,
        description: "配置 clear_event 后由 LiveView 受控清空",
        attributes: %{
          name: "server_clear",
          label: "Server-controlled clear",
          value: "Clear through LiveView",
          allow_clear: true,
          clear_event: "clear"
        }
      },
      %Variation{
        id: :word_limit,
        description: "原生 maxlength 与即时 Unicode 字符计数",
        attributes: %{
          name: "word_limit",
          label: "Word limit",
          value: "A😀中",
          max_length: 10,
          show_word_limit: true,
          placeholder: "Up to 10 characters"
        }
      },
      %VariationGroup{
        id: :password_visibility,
        description: "密码可见性按钮使用 aria-pressed，并支持服务端显式更新",
        variations: [
          %Variation{
            id: :hidden,
            attributes: %{
              name: "password",
              label: "Password",
              type: "password",
              value: "password",
              autocomplete: "current-password"
            }
          },
          %Variation{
            id: :visible,
            attributes: %{
              name: "visible_password",
              label: "Initially visible",
              type: "password",
              value: "password",
              visibility: true,
              autocomplete: "current-password"
            }
          },
          %Variation{
            id: :without_toggle,
            attributes: %{
              name: "password_without_toggle",
              label: "Without toggle",
              type: "password",
              value: "password",
              visibility_toggle: false
            }
          }
        ]
      },
      %Variation{
        id: :custom_height,
        attributes: %{
          name: "custom_height",
          label: "Custom height",
          height: 44,
          placeholder: "44px height"
        }
      },
      %Variation{
        id: :rtl,
        attributes: %{
          name: "rtl",
          label: "اسم المستخدم",
          hint: "أدخل اسم المستخدم",
          placeholder: "مثال",
          dir: "rtl"
        },
        slots: ["<:prefix><.ar_icon name=\"user\" /></:prefix>"]
      }
    ]
  end
end
