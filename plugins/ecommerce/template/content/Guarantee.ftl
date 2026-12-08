<#--
This file is part of Poslotron project by Mikrotron d.o.o.
licensed under the Apache License, Version 2.0 (the
"License"); you may not use this file except in compliance
with the License.  You may obtain a copy of the License at

http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing,
software distributed under the License is distributed on an
"AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
KIND, either express or implied.  See the License for the
specific language governing permissions and limitations
under the License.
-->

<div class="card">
    <div class="card-header">
        <b>${uiLabelMap.EcommerceGuarantee}</b>
    </div>
    <div class="card-body">
        <p style="margin-top: 1rem;">
            <#if (locale == "hr")>
                <img src="/ecommerce/images/Legal guarantee_notice_HR.png" alt="EU zakonsko jamstvo" style="max-width: 100%; border-color: #ccc; border-style: solid; border-width: 1px;" />
            <#else>
                <img src="/ecommerce/images/Legal guarantee_notice_EN.png" alt="EU legal guarnatee" style="max-width: 100%; border-color: #ccc; border-style: solid; border-width: 1px;"/>
            </#if>
        </p>
        <div id="long-description">
            ${uiLabelMap.CommonMore}:
            <a target="_blank" href="${uiLabelMap.EcommerceGuaranteeLink}">
                ${uiLabelMap.EcommerceGuaranteeLink}
            </a>
        </div>
    </div>
</div>


